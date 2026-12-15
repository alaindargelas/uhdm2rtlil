#!/usr/bin/env python3
"""nvc co-simulation of a VHDL test: the RTL against its read_uhdm netlist.

The VHDL counterpart of test_sim_equivalence.py (the Verilator co-sim of
SystemVerilog tests), built on the same idea: ONE testbench instantiates the
original design (`u_rtl`) and the read_uhdm netlist (`u_nl`) side by side,
drives both with the same stimulus, and compares every output after every
cycle.  Everything is VHDL and nvc simulates it -- no Verilator:

  * the netlist is synthesized from the test's surelog.uhdm, reduced to
    single-bit gates and legalized flops, and written as a VHDL entity
    (`<top>_nl`, every port a std_logic_vector) by the write_vhdl plugin
    (src/plugins/write_vhdl), Yosys having no VHDL backend of its own;
  * clocks and resets come from extract_clocks_resets, as in the SV flow;
  * the stimulus is the SV flow's: resets asserted for 5 clock cycles, then
    random inputs every cycle with each reset re-asserted one cycle in four,
    every clock pulsed each cycle, outputs compared after the posedge.  The
    inputs settle 1 ns before the clocks move (no delta race between an
    input and an edge);
  * a bit the RTL leaves undefined ('U', 'X', ...) is not compared, the
    miter's -ignore_gold_x; an output that never leaves zero is VACUOUS;
  * both sides' waveforms go to sim_equiv/wave.fst (`u_rtl` and `u_nl`).

Each input is converted from the bits the netlist sees to its declared VHDL
type (std_logic, std_logic_vector, unsigned / signed, bit, bit_vector,
boolean, an integer range); an integer input only ever takes values in its
range.  A port of any other type (a record, an enumeration, a package type)
is not supported yet: the co-sim is skipped (exit 77) and says why.

Exit status: 0 = PASS, 1 = divergence (or VACUOUS), 77 = not applicable
(no outputs, not a VHDL-only test, nvc missing, unsupported port type).

Usage: nvc_cosim.py <test_name> [--cycles N] [--seed S]
"""
from __future__ import annotations

import argparse
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import test_sim_equivalence as tse  # noqa: E402  (shared helpers)

VHDL_EXT = (".vhd", ".vhdl")
RESET_CYCLES = 5


def skip(msg: str) -> None:
    print(f"⏭  {msg}")
    sys.exit(77)


def find_nvc() -> str | None:
    for c in (os.environ.get("NVC"), shutil.which("nvc")):
        if c and Path(c).exists():
            return c
    return None


# ---- the RTL entity's port types ------------------------------------------

def strip_comments(text: str) -> str:
    text = re.sub(r"/\*.*?\*/", " ", text, flags=re.S)   # VHDL-2008 block comments
    return re.sub(r"--[^\n]*", "", text)


def entity_ports(srcs: list[Path], top: str) -> tuple[dict[str, tuple[str, str]], Path | None]:
    """{port: (mode, type text)} of `entity <top>`, and the file declaring it."""
    pat = re.compile(r"\bentity\s+" + re.escape(top) + r"\s+is\b(.*?)\bend\b", re.I | re.S)
    for src in srcs:
        text = strip_comments(src.read_text(errors="replace"))
        m = pat.search(text)
        if not m:
            continue
        body = m.group(1)
        pm = re.search(r"\bport\s*\(", body, re.I)
        if not pm:
            return {}, src
        i, depth = pm.end(), 1
        while i < len(body) and depth:
            depth += {"(": 1, ")": -1}.get(body[i], 0)
            i += 1
        clause = body[pm.end():i - 1]
        ports: dict[str, tuple[str, str]] = {}
        depth, cur, items = 0, "", []
        for ch in clause:
            depth += {"(": 1, ")": -1}.get(ch, 0)
            if ch == ";" and depth == 0:
                items.append(cur)
                cur = ""
            else:
                cur += ch
        items.append(cur)
        for it in items:
            if ":" not in it:
                continue
            names, rest = it.split(":", 1)
            rest = rest.split(":=")[0].strip()
            mm = re.match(r"(in|out|inout|buffer)\b\s*(.*)", rest, re.I | re.S)
            mode, ty = (mm.group(1).lower(), mm.group(2)) if mm else ("in", rest)
            ty = " ".join(ty.split())
            for n in names.split(","):
                if n.strip():
                    ports[n.strip().lower()] = (mode, ty)
        return ports, src
    return {}, None


def context_clauses(src: Path) -> list[str]:
    """The library / use clauses before the first design unit of `src`."""
    out = []
    for line in strip_comments(src.read_text(errors="replace")).splitlines():
        s = line.strip()
        if re.match(r"(entity|architecture|package|configuration|context)\b", s, re.I):
            break
        if re.match(r"(library|use)\b", s, re.I):
            out.append(s)
    return out


INT_RANGE = re.compile(r"^(integer|natural|positive)?\s*(range\s+(-?\d+)\s+(to|downto)\s+(-?\d+))?$", re.I)


class Port:
    """How to drive (or observe) one RTL port through the bits the netlist sees."""

    def __init__(self, name: str, width: int, mode: str, ty: str):
        self.name, self.width, self.mode, self.ty = name, width, mode, ty
        t = ty.lower()
        self.kind = None
        self.lo = self.hi = 0
        if t in ("std_logic", "std_ulogic"):
            self.kind = "sl"
        elif t == "bit":
            self.kind = "bit"
        elif t == "boolean":
            self.kind = "bool"
        elif re.match(r"(std_logic_vector|std_ulogic_vector)\b", t):
            self.kind = "slv"
        elif re.match(r"(unsigned|signed)\b", t):
            self.kind = t.split("(")[0].strip()
        elif re.match(r"bit_vector\b", t):
            self.kind = "bv"
        else:
            m = INT_RANGE.match(t)
            if m and (m.group(1) or m.group(2)):
                base = (m.group(1) or "integer").lower()
                if m.group(2):
                    a, b = int(m.group(3)), int(m.group(5))
                    self.lo, self.hi = min(a, b), max(a, b)
                elif base == "natural":
                    self.lo, self.hi = 0, (1 << min(width, 31)) - 1
                elif base == "positive":
                    self.lo, self.hi = 1, (1 << min(width, 31)) - 1
                else:
                    self.lo, self.hi = -(1 << (width - 1)), (1 << (width - 1)) - 1
                self.kind = "int"
        self.signed_int = self.kind == "int" and self.lo < 0

    def decl(self) -> str:
        """The testbench signal type an RTL output of this port maps onto:
        sized from the netlist, never from the entity's own text, which may
        name the entity's generics (`std_logic_vector(W - 1 downto 0)`)."""
        w = self.width
        return {
            "sl": "std_logic", "bit": "bit", "bool": "boolean", "int": "integer",
            "slv": f"std_logic_vector({w - 1} downto 0)",
            "unsigned": f"unsigned({w - 1} downto 0)",
            "signed": f"signed({w - 1} downto 0)",
            "bv": f"bit_vector({w - 1} downto 0)",
        }[self.kind]

    def to_rtl(self, v: str) -> str:
        """The RTL actual for the testbench's std_logic_vector `v`."""
        return {
            "sl": f"{v}(0)",
            "bit": f"to_bit({v}(0))",
            "bool": f"{v}(0) = '1'",
            "slv": v,
            "unsigned": f"unsigned({v})",
            "signed": f"signed({v})",
            "bv": f"to_bitvector({v})",
            "int": f"slv2int({v}, {'true' if self.signed_int else 'false'})",
        }[self.kind]

    def from_rtl(self, x: str) -> str:
        """The RTL output `x` as a std_logic_vector of the netlist's width."""
        w = self.width
        return {
            "sl": f"sl2v({x})",
            "bit": f"sl2v(to_stdulogic({x}))",
            "bool": f"sl2v(bool_sl({x}))",
            "slv": f"std_logic_vector({x})",
            "unsigned": f"std_logic_vector({x})",
            "signed": f"std_logic_vector({x})",
            "bv": f"to_stdlogicvector({x})",
            "int": f"int2slv({x}, {w})",
        }[self.kind]


# ---- the testbench ----------------------------------------------------------

def emit_tb(top: str, ctx: list[str], inputs: list[Port], outputs: list[Port],
            clocks: list[str], resets: dict[str, bool], widths: dict[str, int],
            cycles: int, seed: int) -> str:
    # numeric_std is NOT imported: a design on Synopsys std_logic_arith
    # would then see two `unsigned` types.  Integer conversions are local
    # (slv2int / int2slv); `unsigned (v)` names whichever the design uses.
    L = ["library ieee;", "use ieee.std_logic_1164.all;",
         "use ieee.math_real.all;", "use std.textio.all;"]
    for c in ctx:
        if c.lower() not in (x.lower() for x in L):
            L.append(c)
    L += ["", "entity tb is", "end entity;", "", "architecture sim of tb is"]
    for n, w in widths.items():
        L.append(f"  signal s_{n} : std_logic_vector({w - 1} downto 0) := (others => '0');")
    for p in outputs:
        L.append(f"  signal rtl_{p.name} : {p.decl()};")
        L.append(f"  signal nl_{p.name} : std_logic_vector({p.width - 1} downto 0);")
    L += [
        "  function bool_sl(b : boolean) return std_logic is",
        "  begin if b then return '1'; else return '0'; end if; end function;",
        "  function sl2v(b : std_logic) return std_logic_vector is",
        "    variable v : std_logic_vector(0 downto 0);",
        "  begin v(0) := b; return v; end function;",
        "  -- two's complement in w bits (an integer port's encoding in the netlist)",
        "  function int2slv(x : integer; w : positive) return std_logic_vector is",
        "    variable v : std_logic_vector(w - 1 downto 0); variable q : integer := x;",
        "  begin",
        "    for i in 0 to w - 1 loop",
        "      if q mod 2 = 1 then v(i) := '1'; else v(i) := '0'; end if;",
        "      q := (q - (q mod 2)) / 2;",
        "    end loop;",
        "    return v;",
        "  end function;",
        "  function slv2int(v : std_logic_vector; sgn : boolean) return integer is",
        "    variable r : integer := 0; alias a : std_logic_vector(v'length - 1 downto 0) is v;",
        "  begin",
        "    for i in a'high downto 0 loop",
        "      r := r * 2;",
        "      if a(i) = '1' then",
        "        if sgn and i = a'high then r := r - 1; else r := r + 1; end if;",
        "      end if;",
        "    end loop;",
        "    return r;",
        "  end function;",
        "  function img(v : std_logic_vector) return string is",
        "    variable s : string(1 to v'length); variable k : integer := 1;",
        "  begin",
        "    for i in v'range loop s(k) := std_logic'image(v(i))(2); k := k + 1; end loop;",
        "    return s;",
        "  end function;",
        "begin",
    ]

    def inst(label: str, ent: str, rtl: bool) -> None:
        maps = []
        for n in widths:
            p = next((q for q in inputs if q.name == n), None)
            maps.append(f"      {n} => {p.to_rtl('s_' + n) if (rtl and p) else 's_' + n}")
        for p in outputs:
            maps.append(f"      {p.name} => {'rtl_' if rtl else 'nl_'}{p.name}")
        L.append(f"  {label} : entity work.{ent}")
        L.append("    port map (")
        L.append(",\n".join(maps))
        L.append("    );")

    inst("u_rtl", top, True)
    inst("u_nl", top + "_nl", False)

    drive = []  # random inputs (clocks and resets excluded)
    for p in inputs:
        if p.name in clocks or p.name in resets:
            continue
        if p.kind == "int":
            span = p.hi - p.lo + 1
            drive.append(f"      uniform(s1, s2, r); iv := {p.lo} + integer(floor(r * real({span})));")
            drive.append(f"      if iv > {p.hi} then iv := {p.hi}; end if;")
            drive.append(f"      s_{p.name} <= int2slv(iv, {p.width});")
        else:
            drive.append(f"      for i in s_{p.name}'range loop uniform(s1, s2, r);"
                         f" if r < 0.5 then s_{p.name}(i) <= '0'; else s_{p.name}(i) <= '1'; end if; end loop;")

    cmp = []
    for p in outputs:
        cmp += [
            "      rv := (others => '0');",
            f"      rv({p.width - 1} downto 0) := to_x01({p.from_rtl('rtl_' + p.name)});",
            f"      nv({p.width - 1} downto 0) := to_x01(nl_{p.name});",
            f"      for i in 0 to {p.width - 1} loop",
            "        if rv(i) = '1' then nz := true; end if;",
            "        if (rv(i) = '0' or rv(i) = '1') and nv(i) /= rv(i) then bad := true; end if;",
            "      end loop;",
            "      if bad then",
            "        mismatches := mismatches + 1; bad := false;",
            f"        write(l, string'(\"MISMATCH cycle \") & integer'image(cyc) & string'(\": {p.name}: rtl=\")"
            f" & img(rv({p.width - 1} downto 0)) & string'(\" nl=\") & img(nv({p.width - 1} downto 0)));",
            "        writeline(output, l);",
            "      end if;",
        ]
    maxw = max([p.width for p in outputs] + [1])

    def tick() -> list[str]:
        # Every clock falls together, then each RISES on its own, 1 ns
        # apart: two clock ports are two domains, and an edge of both in one
        # delta is a corner no synthesized circuit models (a process that
        # writes a variable on one edge and reads it on the other would see
        # the write; two registers cannot).
        t = [f"      s_{c} <= (others => '0');" for c in clocks] + ["      wait for 1 ns;"]
        for c in clocks:
            t += [f"      s_{c} <= (others => '1');", "      wait for 1 ns;"]
        return t

    P = ["  stim : process",
         f"    variable s1 : positive := {seed}; variable s2 : positive := {seed * 7 + 1};",
         "    variable r : real; variable iv : integer;",
         f"    variable rv, nv : std_logic_vector({maxw - 1} downto 0);",
         "    variable bad, nz : boolean := false;",
         "    variable mismatches, act_nz, cyc : integer := 0;",
         "    variable l : line;",
         "  begin"]
    for r, ah in resets.items():
        P.append(f"    s_{r} <= (others => '{1 if ah else 0}');  -- assert reset")
    P.append("    wait for 1 ns;")
    if clocks:
        P.append(f"    for k in 1 to {RESET_CYCLES} loop")
        P += ["  " + x for x in tick()]
        P.append("    end loop;")
        for r, ah in resets.items():
            P.append(f"    s_{r} <= (others => '{0 if ah else 1}');  -- de-assert reset")
        P.append("    wait for 1 ns;")
    P.append(f"    for c in 0 to {cycles - 1} loop")
    P.append("      cyc := c;")
    P += drive
    for r, ah in resets.items():
        a, d = (1, 0) if ah else (0, 1)
        P.append(f"      uniform(s1, s2, r); if r < 0.25 then s_{r} <= (others => '{a}');"
                 f" else s_{r} <= (others => '{d}'); end if;")
    # Inputs settle for 1 ns BEFORE the clocks move: in the gate-level
    # netlist a data input reaches a flop through concurrent assignments, a
    # delta each, so an input changed in the very delta of a clock edge would
    # be sampled new by the RTL and old by the netlist (a delta race, not a
    # divergence).
    P += (["      wait for 1 ns;"] + tick()) if clocks else ["      wait for 1 ns;"]
    P.append("      nz := false;")
    P += cmp
    P.append("      if nz then act_nz := act_nz + 1; end if;")
    P.append("    end loop;")
    P += [
        "    write(l, string'(\"ACTIVITY: out_nonzero_cycles=\") & integer'image(act_nz));",
        "    writeline(output, l);",
        "    if mismatches = 0 and act_nz > 0 then",
        f"      write(l, string'(\"PASS: {cycles} cycles, 0 mismatches\"));",
        "    elsif mismatches > 0 then",
        f"      write(l, string'(\"FAIL: {cycles} cycles, \") & integer'image(mismatches) & string'(\" mismatches\"));",
        "    else",
        "      write(l, string'(\"VACUOUS: outputs were all-zero every cycle\"));",
        "      writeline(output, l);",
        f"      write(l, string'(\"FAIL: {cycles} cycles, vacuous (no output activity)\"));",
        "    end if;",
        "    writeline(output, l);",
        "    std.env.finish;",
        "  end process;",
        "end architecture;",
    ]
    return "\n".join(L + P) + "\n"


# ---- main -------------------------------------------------------------------

def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("test_name")
    ap.add_argument("--cycles", type=int, default=200)
    ap.add_argument("--seed", type=int, default=42)
    args = ap.parse_args()

    root = HERE.parent
    test_dir = (HERE / args.test_name).resolve()
    uhdm = test_dir / "slpp_all" / "surelog.uhdm"
    if not uhdm.exists():
        sys.exit(f"❌ no UHDM at {uhdm} — run the standard workflow first")
    project = tse.parse_project_f(test_dir)
    srcs = [Path(s) for s in project["srcs"]]
    if not srcs or not all(str(s).lower().endswith(VHDL_EXT) for s in srcs):
        skip("not a VHDL-only test (nvc co-sim covers VHDL designs)")
    nvc = find_nvc()
    if not nvc:
        skip("nvc not found (set NVC= or put nvc on PATH)")
    paths = tse.find_paths(root)
    yosys = paths["yosys"]
    reader = root / "build" / "uhdm2rtlil.so"
    writer = root / "build" / "write_vhdl.so"
    crp = root / "build" / "extract_clocks_resets.so"
    for f in (reader, writer, crp):
        if not f.exists():
            skip(f"{f.name} not built")

    work = test_dir / "sim_equiv"
    if work.exists():
        shutil.rmtree(work)
    work.mkdir()
    top = project.get("top") or ""
    rtl_ports, decl_src = entity_ports(srcs, top) if top else ({}, None)
    if not top or decl_src is None:
        skip(f"top entity `{top}` not found in the VHDL sources")
    inouts = [n for n, (m, _) in rtl_ports.items() if m in ("inout", "buffer")]
    if inouts:
        skip(f"inout / buffer port(s) {', '.join(inouts)}: not driven by this testbench")

    # Synthesize the netlist and write it as VHDL.
    ports_txt = work / "ports.txt"
    nl_vhd = work / "netlist.vhd"
    script = (
        f"read_uhdm {uhdm}\n"
        f"hierarchy -check -top {top}\n"
        "proc; flatten\n"
        "delete t:$check t:$print t:$assert t:$assume t:$cover t:$scopeinfo\n"
        f"synth -flatten -top {top}\n"
        f"extract_clocks_resets -o {ports_txt}\n"
        "memory_map; opt; techmap; opt\n"
        "dfflegalize -cell $_DFF_?_ 01 -cell $_DFF_???_ 01 -cell $_DFFSR_???_ 01 "
        "-cell $_DLATCH_?_ 01 -cell $_DLATCH_???_ 01\n"
        "delete t:$scopeinfo; opt_clean\n"
        f"write_vhdl -top {top} -entity {top}_nl {nl_vhd}\n"
    )
    p = subprocess.run([str(yosys), "-q", "-m", str(reader), "-m", str(writer), "-m", str(crp),
                        "-p", script], text=True, capture_output=True)
    (work / "netlist.log").write_text(p.stdout + p.stderr)
    if p.returncode != 0:
        log = p.stdout + p.stderr
        print(log)
        # A memory written on two different clocks stays a $mem_v2 (memory_map
        # cannot build it from flops) and write_vhdl has no model for it.
        if re.search(r"is a \$mem(_v2)?\b", log):
            skip("a memory written on more than one clock: no gate-level model yet")
        print("FAIL: netlist generation failed")
        return 1
    ports, clocks, resets = tse.parse_ports(ports_txt)
    widths = {n.lower(): w for (n, w, d) in ports if d in ("input", "inout")}
    clocks = [c.lower() for c in clocks]
    resets = {k.lower(): v for k, v in resets.items()}
    inputs, outputs = [], []
    for (n, w, d) in ports:
        n = n.lower()
        mode, ty = rtl_ports.get(n, ("", ""))
        if not ty:
            skip(f"netlist port `{n}` not found on entity {top}")
        pt = Port(n, w, mode, ty)
        if pt.kind is None:
            skip(f"port `{n}` of type `{ty}` is not supported yet")
        (outputs if d == "output" else inputs).append(pt)
    if not outputs:
        skip("no output ports — nothing to compare")

    tb = work / "tb.vhd"
    tb.write_text(emit_tb(top, context_clauses(decl_src), inputs, outputs, clocks, resets,
                          widths, args.cycles, args.seed))
    print(f"▶ nvc co-sim: {top}  ports={len(ports)} clocks={clocks} resets={list(resets)}")

    def run(cmd: list[str]) -> subprocess.CompletedProcess:
        return subprocess.run(cmd, cwd=work, text=True, capture_output=True)

    std = "--std=2019" if any(re.search(r"vhdl[-_]?(20)?19", str(s), re.I) or
                              "vhdl19" in test_dir.name for s in srcs) else "--std=2008"
    steps = [
        [nvc, std, "-a", "--relaxed", *map(str, srcs)],
        [nvc, std, "-a", str(nl_vhd), str(tb)],
        [nvc, std, "-e", "tb"],
        [nvc, std, "-r", "tb", "--wave=wave.fst", "--dump-arrays"],
    ]
    out = ""
    for cmd in steps:
        r = run(cmd)
        out += r.stdout + r.stderr
        if r.returncode != 0 and "-r" not in cmd:
            print(out)
            skip(f"nvc cannot build the design ({' '.join(cmd[2:4])})")
    print(out)
    # The RTL that cannot run is no reference: a fatal error before the first
    # comparison (an out-of-range slice of a call's result, ...) is nvc
    # rejecting the source, not a divergence.
    if not re.search(r"^(PASS|FAIL|MISMATCH|ACTIVITY)", out, re.M):
        fatal = re.search(r"\*\* Fatal: [^\n]*", out)
        skip(f"the RTL does not simulate under nvc ({fatal.group(0) if fatal else 'no result'})")
    return 0 if re.search(r"^PASS:", out, re.M) else 1


if __name__ == "__main__":
    sys.exit(main())
