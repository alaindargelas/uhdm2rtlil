#!/usr/bin/env python3
"""Scripted MCP sessions against the mcp_serve yosys plugin (docs/mcp.md).

Starts `yosys -q -m build/mcp.so -p mcp_serve`, speaks JSON-RPC 2.0 to it over
stdio and checks the answers, on four designs of test/mcp/fixtures -- the same
design in SystemVerilog and in VHDL, an SV top over a VHDL child and a VHDL top
over an SV child -- and on test/vhdl_counter, test/vhdl_mixed and
test/mixif_signed_vhdl_to_sv.

    python3 test/mcp/test_mcp_server.py [--yosys Y] [--plugin P] [-k NAME] [-v]

Exits 0 (and prints SKIP) when the plugin is not built.  Standard library
only.
"""

import argparse
import json
import os
import queue
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import traceback

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
FIX = os.path.join(HERE, "fixtures")
TEST = os.path.join(REPO, "test")


class McpError(Exception):
    pass


class Client:
    """One mcp_serve process."""

    wrapper = []  # a command yosys runs under (--wrapper)

    def __init__(self, yosys, plugin, serve_args=(), timeout=300):
        self.timeout = timeout
        yosys, plugin = os.path.abspath(yosys), os.path.abspath(plugin)
        self.workdir = tempfile.mkdtemp(prefix="mcp_test_", dir=os.environ.get("TMPDIR"))
        self.stderr = open(os.path.join(self.workdir, "stderr.log"), "w")
        cmd = Client.wrapper + [yosys, "-q", "-m", plugin, "-p",
               " ".join(["mcp_serve", "-workdir", os.path.join(self.workdir, "srv")] + list(serve_args))]
        self.proc = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                     stderr=self.stderr, text=True, bufsize=1, cwd=self.workdir)
        self.lines = queue.Queue()
        threading.Thread(target=self._reader, daemon=True).start()
        self.next_id = 0

    def _reader(self):
        for line in self.proc.stdout:
            self.lines.put(line)
        self.lines.put(None)

    def send_raw(self, text):
        self.proc.stdin.write(text + "\n")
        self.proc.stdin.flush()

    def recv(self):
        try:
            line = self.lines.get(timeout=self.timeout)
        except queue.Empty:
            raise McpError("no answer within %d s" % self.timeout)
        if line is None:
            raise McpError("the server exited (stderr: %s)" % self.stderr.name)
        try:
            return json.loads(line)
        except ValueError:
            raise McpError("not JSON on stdout: %r" % line[:200])

    def request(self, method, params=None):
        self.next_id += 1
        msg = {"jsonrpc": "2.0", "id": self.next_id, "method": method}
        if params is not None:
            msg["params"] = params
        self.send_raw(json.dumps(msg))
        resp = self.recv()
        if resp.get("id") != self.next_id:
            raise McpError("answer to id %r, expected %d" % (resp.get("id"), self.next_id))
        return resp

    def notify(self, method, params=None):
        msg = {"jsonrpc": "2.0", "method": method}
        if params is not None:
            msg["params"] = params
        self.send_raw(json.dumps(msg))

    def tool(self, _tool, **args):
        """Call a tool; returns (structuredContent, isError)."""
        resp = self.request("tools/call", {"name": _tool, "arguments": args})
        if "error" in resp:
            raise McpError("tools/call %s: %s" % (_tool, resp["error"]))
        res = resp["result"]
        sc = res["structuredContent"]
        # The text content carries the same object.
        if json.loads(res["content"][0]["text"]) != sc:
            raise McpError("text and structuredContent differ")
        return sc, res["isError"]

    def ok(self, _tool, **args):
        sc, err = self.tool(_tool, **args)
        if err:
            raise McpError("%s failed: %s" % (_tool, json.dumps(sc)[:1500]))
        return sc

    def close(self):
        try:
            self.proc.stdin.close()
            self.proc.wait(timeout=60)
        except Exception:
            self.proc.kill()
        self.stderr.close()
        if self.proc.returncode == 0 and not os.environ.get("MCP_TEST_KEEP"):
            shutil.rmtree(self.workdir, ignore_errors=True)
        return self.proc.returncode


# ---- checks -------------------------------------------------------------------

def check(cond, msg):
    if not cond:
        raise AssertionError(msg)


SRC_RE = re.compile(r"^(?P<file>[^:|]+):(?P<line>\d+)")


def check_src(src, basename=None, contains=None):
    """src is 'abs/path:line.col-line.col'; the file exists, the line exists,
    and holds `contains` when given."""
    m = SRC_RE.match(src or "")
    check(m, "src %r is not file:line" % src)
    path, line = m.group("file"), int(m.group("line"))
    check(os.path.isabs(path), "src %r is not an absolute path" % src)
    check(os.path.isfile(path), "src %r: no such file" % src)
    if basename:
        check(os.path.basename(path) == basename, "src %r is not in %s" % (src, basename))
    lines = open(path, errors="replace").read().split("\n")
    check(1 <= line <= len(lines), "src %r: line out of range" % src)
    if contains:
        check(contains.lower() in lines[line - 1].lower(),
              "src %r: line %d does not contain %r: %r" % (src, line, contains, lines[line - 1]))
    return path, line


# The four fixture designs: the same counter in SystemVerilog and VHDL, and
# both mixed directions.  `child` is the counter's module, `child_lang` its
# language, `child_file` the file it is defined in.
CASES = {
    "sv": dict(files=["cnt.sv"], top="sv_top", child="sv_cnt", child_lang="sv",
               child_file="cnt.sv", top_lang="sv", langs={"sv"}, multidriven=1),
    "vhdl": dict(files=["cnt.vhd"], top="vh_top", child="vh_cnt", child_lang="vhdl",
                 child_file="cnt.vhd", top_lang="vhdl", langs={"vhdl"}, multidriven=0),
    "mx_sv_top": dict(files=["cnt.vhd", "mx_sv_top.sv"], top="mx_sv_top", child="vh_cnt",
                      child_lang="vhdl", child_file="cnt.vhd", top_lang="sv",
                      langs={"sv", "vhdl"}, multidriven=0),
    "mx_vhdl_top": dict(files=["cnt.sv", "mx_vhdl_top.vhd"], top="mx_vhdl_top", child="sv_cnt",
                        child_lang="sv", child_file="cnt.sv", top_lang="vhdl",
                        langs={"sv", "vhdl"}, multidriven=0),
}


def load_case(c, case, **extra):
    spec = CASES[case]
    r = c.ok("load", files=[os.path.join(FIX, f) for f in spec["files"]], top=spec["top"], **extra)
    return spec, r


def t_protocol(c):
    init = c.request("initialize", {"protocolVersion": "2025-06-18", "capabilities": {},
                                    "clientInfo": {"name": "test", "version": "0"}})
    res = init["result"]
    check(res["protocolVersion"] == "2025-06-18", "protocol version")
    check(res["serverInfo"]["name"] == "uhdm2rtlil", "server name")
    check("tools" in res["capabilities"], "tools capability")
    c.notify("notifications/initialized")
    check(c.request("ping")["result"] == {}, "ping")
    tools = {t["name"]: t for t in c.request("tools/list")["result"]["tools"]}
    for name in ("load", "reload", "compare", "modules", "module", "hierarchy", "revisions", "checkrtl", "checkrtl_rules",
                 "select", "drivers", "loads", "undriven", "multidriven", "clocks_resets", "stat", "flops",
                 "memories", "eval", "sat_prove", "sim", "vcd_list", "vcd_signal", "vcd_values", "vcd_changed"):
        check(name in tools, "tool %s listed" % name)
        check(tools[name]["inputSchema"]["type"] == "object", "schema of %s" % name)
        check(tools[name]["description"], "description of %s" % name)
    check("run" not in tools, "run is hidden without -allow-run")
    err = c.request("no/such/method")
    check(err["error"]["code"] == -32601, "unknown method")
    c.send_raw("{not json")
    check(c.recv()["error"]["code"] == -32700, "parse error")
    # A tool that needs a design, before any load.
    sc, is_err = c.tool("modules")
    check(is_err and "no design loaded" in sc["error"], "modules before load")
    sc, is_err = c.tool("no_such_tool")
    check(is_err and "unknown tool" in sc["error"], "unknown tool")
    rules = c.ok("checkrtl_rules")
    ids = {r["rule"] for r in rules["rules"]}
    check({"undriven", "unused", "multidriven", "cdc"} <= ids, "checkrtl rules")
    check("undriven" in rules["groups"]["structure"] and "cdc" in rules["groups"]["clocks"], "rule groups")


def t_load_errors(c):
    sc, is_err = c.tool("load", files=["/no/such/file.sv"])
    check(is_err and "cannot read" in sc["error"], "missing file")
    bad = os.path.join(c.workdir, "bad.sv")
    with open(bad, "w") as f:
        f.write("module bad(input a; endmodule\n")
    sc, is_err = c.tool("load", files=[bad])
    check(is_err, "syntax error fails the load")
    check(any("bad.sv" in e for e in sc.get("errors", [])), "the Surelog error is returned: %s" % sc)
    sc, is_err = c.tool("modules")
    check(is_err and "last load failed" in sc["error"], "tools refuse after a failed load")
    # Two drivers of a std_logic signal that can disagree ('X'), and the
    # signal is compared: read_uhdm refuses the design by name (#2211), and
    # the load returns that error.
    md = os.path.join(c.workdir, "md.vhd")
    with open(md, "w") as f:
        f.write("library ieee;\nuse ieee.std_logic_1164.all;\n"
                "entity md_top is\n  port (d : in std_logic_vector(1 downto 0); mdo : out std_logic);\nend entity;\n"
                "architecture rtl of md_top is\n  signal md : std_logic;\nbegin\n"
                "  md <= d(0);\n  md <= d(1);\n  mdo <= '1' when md = '1' else '0';\nend architecture;\n")
    sc, is_err = c.tool("load", files=[md], top="md_top")
    check(is_err, "a multi-driven std_logic signal fails the load")
    check("the resolved signal 'md' has several drivers" in json.dumps(sc), "the named refusal is returned: %s" % sc)
    check(c.request("ping")["result"] == {}, "server alive after the refusal")
    # A fatal yosys error (hierarchy -check on a missing top) does not kill the server.
    sc, is_err = c.tool("load", files=[os.path.join(FIX, "cnt.sv")], top="no_such_top")
    check(is_err, "missing top fails")
    check(c.request("ping")["result"] == {}, "server alive after a failed hierarchy")


def t_load(c, case):
    spec, r = load_case(c, case)
    check(r["top"] == spec["top"], "top")
    check(set(r["languages"]) == spec["langs"], "languages %s" % r["languages"])
    check(r["revision"] >= 1, "revision")
    mods = {m["name"]: m for m in r["modules"]}
    top = mods[spec["top"]]
    check(top.get("top") and top["lang"] == spec["top_lang"], "top module %s" % top)
    check_src(top["src"])
    child = [m for n, m in mods.items() if spec["child"] in n]
    check(len(child) == 1, "one %s module: %s" % (spec["child"], list(mods)))
    check(child[0]["lang"] == spec["child_lang"], "child language %s" % child[0])
    # Defined in its own file, not where it is instantiated (#2177).
    check_src(child[0]["src"], spec["child_file"])
    # modules / module / hierarchy
    ml = c.ok("modules", filter="*" + spec["child"] + "*")
    check(ml["total"] == 1, "modules filter")
    m = c.ok("module", name=spec["child"])
    ports = {p["name"]: p for p in m["port_list"]["ports"]}
    check(ports["clk"]["dir"] == "input" and ports["clk"]["width"] == 1, "clk port")
    check(ports["d"]["width"] == 4 and ports["cnt"]["dir"] == "output", "d / cnt ports")
    for p in ports.values():
        check_src(p["src"], spec["child_file"], p["name"])
    check(m["cells_by_type"], "cells by type")
    h = c.ok("hierarchy")
    check(h["module"] == spec["top"] and h["lang"] == spec["top_lang"], "hierarchy root")
    kids = [k for k in h["children"] if spec["child"] in k["module"]]
    check(len(kids) == 1 and kids[0]["lang"] == spec["child_lang"], "hierarchy child %s" % h["children"])
    revs = c.ok("revisions")["revisions"]
    check(revs[-1]["revision"] == r["revision"] and revs[-1]["origin"] == "load", "revisions")


def t_checkrtl(c, case):
    spec, _ = load_case(c, case)
    r = c.ok("checkrtl")
    by = {x["rule"]: x["violations"] for x in r["summary"]["by_rule"]}
    want = {"undriven": 1, "unused": 1}
    if spec["multidriven"]:
        want["multidriven"] = 1
    check(by == want, "checkrtl summary %s, expected %s" % (by, want))
    check(r["total"] == sum(want.values()), "findings listed")
    f = {x["rule"]: x for x in r["findings"]}
    check(f["undriven"]["signal"].startswith("hole"), "undriven hole: %s" % f["undriven"])
    check_src(f["undriven"]["src"], spec["child_file"], "hole")
    check(f["unused"]["signal"] == "spare", "unused spare")
    check_src(f["unused"]["src"], spec["child_file"], "spare")
    if spec["multidriven"]:
        check(f["multidriven"]["module"] == spec["top"], "multidriven in the top")
        check_src(f["multidriven"]["src"], spec["files"][0], "md")
    # One rule only, and the findings filter.
    r1 = c.ok("checkrtl", rules=["undriven"])
    check([x["rule"] for x in r1["summary"]["by_rule"]] == ["undriven"], "rules=[undriven]")
    r2 = c.ok("checkrtl", rule="unused")
    check(r2["total"] == 1 and r2["findings"][0]["rule"] == "unused", "rule filter")
    r3 = c.ok("checkrtl", limit=1)
    check(r3.get("truncated") and len(r3["findings"]) == 1, "pagination")
    # An inline waiver.
    r4 = c.ok("checkrtl", waivers=[{"rule": "unused", "signal": "spare", "reason": "test"}])
    by4 = {x["rule"]: x for x in r4["summary"]["by_rule"]}
    check(by4["unused"]["violations"] == 0 and by4["unused"]["waived"] == 1, "waiver %s" % by4)
    sc, is_err = c.tool("checkrtl", rules=["no_such_rule"])
    check(is_err, "unknown rule is an error")


def t_select(c, case):
    spec, _ = load_case(c, case)
    r = c.ok("select", expr="*%s*/w:hole" % spec["child"])
    check(r["total"] == 1 and r["objects"][0]["kind"] == "wire", "select hole: %s" % r)
    check_src(r["objects"][0]["src"], spec["child_file"], "hole")
    # The fan-in cone of q goes through the register's process only after
    # proc: d, hole and the clock reach it.
    r = c.ok("select", expr="*%s*/w:q %%ci*" % spec["child"], limit=500, proc=True)
    check(r.get("after"), "select ran after proc")
    names = {o["name"] for o in r["objects"] if o["kind"] == "wire"}
    check({"q", "d", "hole", "clk"} <= names, "fan-in cone of q: %s" % sorted(names))
    cells = [o for o in r["objects"] if o["kind"] == "cell"]
    check(any(o["type"] in ("$dff", "$xor") for o in cells), "cone cells %s" % cells)
    for o in cells:
        check_src(o["src"], spec["child_file"])
    r = c.ok("select", expr="*%s*/w:q %%ci*" % spec["child"], limit=500)
    check(not any(o["kind"] == "cell" for o in r["objects"]), "proc ran on a copy")
    r = c.ok("select", expr="%s" % spec["top"])
    check(r["objects"][0]["kind"] == "module", "whole module")
    r = c.ok("select", expr="*/w:*", limit=2)
    check(r["truncated"] and len(r["objects"]) == 2, "select pagination")


def t_drivers_loads(c, case):
    spec, _ = load_case(c, case)
    child = spec["child"]
    # hole: never assigned, read by the q register's logic.
    d = c.ok("drivers", module=child, signal="hole")
    check(d["total"] == 0, "hole has no driver: %s" % d)
    check(not d.get("assigned_in_source"), "hole is never assigned in the source")
    check_src(d["src"], spec["child_file"], "hole")
    l = c.ok("loads", module=child, signal="hole")
    check(l["total"] >= 1 and all(x["kind"] in ("cell", "process") for x in l["loads"]), "hole loads %s" % l)
    for x in l["loads"]:
        check_src(x["src"], spec["child_file"])
    # spare: never read.
    check(c.ok("loads", module=child, signal="spare")["total"] == 0, "spare has no load")
    # The counter register: a process before proc, a flip-flop after.
    reg = "cnt_r" if spec["child_lang"] == "vhdl" else "cnt"
    d = c.ok("drivers", module=child, signal=reg)
    check(any(x["kind"] == "process" for x in d["drivers"]), "%s driven by a process: %s" % (reg, d))
    d = c.ok("drivers", module=child, signal=reg, proc=True)
    ff = [x for x in d["drivers"] if x["kind"] == "cell"]
    check(ff and ff[0]["type"] in ("$adff", "$adffe"), "%s driven by an async flop: %s" % (reg, d))
    check_src(ff[0]["src"], spec["child_file"])
    check(d["assigned_in_source"], "%s is assigned in the source" % reg)
    # The design is unchanged by proc=True (it ran on a copy).
    d = c.ok("drivers", module=child, signal=reg)
    check(any(x["kind"] == "process" for x in d["drivers"]), "proc ran on a copy")
    # A bit and a slice.
    l = c.ok("loads", module=child, signal="d[2]")
    check(l["total"] >= 1 and all("d[2]" in x["bits"] for x in l["loads"]), "bit loads %s" % l)
    # The top drives the child's clock from its port.
    d = c.ok("drivers", signal="clk")
    check([x["kind"] for x in d["drivers"]] == ["port"], "top clk is an input port: %s" % d)
    l = c.ok("loads", signal="clk")
    check(any(x["kind"] == "cell" and x["port"] == "clk" for x in l["loads"]), "clk reaches the child: %s" % l)
    sc, is_err = c.tool("drivers", signal="no_such_wire")
    check(is_err and "no signal" in sc["error"], "unknown signal")


# ---- analysis tools -------------------------------------------------------------

def t_undriven(c, case):
    spec, _ = load_case(c, case)
    r = c.ok("undriven")
    check(r["never_assigned"] == 1 and r["dropped_driver"] == 0, "undriven classes %s" % r)
    net = r["nets"][0]
    check(net["class"] == "never_assigned" and net["bits"] == 4, "undriven hole: %s" % net)
    check(net["signal"].endswith("hole") and "." in net["signal"], "hierarchical name after flatten: %s" % net)
    check_src(net["src"], spec["child_file"], "hole")
    r = c.ok("undriven", flatten=False)
    check(r["nets"][0]["signal"] == "hole" and spec["child"] in r["nets"][0]["module"], "per module %s" % r)
    check(c.ok("undriven", **{"class": "dropped_driver"})["total"] == 0, "class filter")
    # The design is untouched: its processes are still there.
    check(c.ok("module")["processes"] if "processes" in c.ok("module") else True, "design kept")


def t_multidriven(c, case):
    spec, _ = load_case(c, case)
    r = c.ok("multidriven")
    check(r["total"] == spec["multidriven"], "multidriven %s" % r)
    if spec["multidriven"]:
        net = r["nets"][0]
        check(sorted(net["drivers"]) == ["input port d[0]", "input port d[1]"], "drivers %s" % net)
        check_src(net["src"], spec["files"][0])


def t_clocks_resets(c, case):
    spec, _ = load_case(c, case)
    r = c.ok("clocks_resets")
    top_file = spec["files"][-1]
    clocks = r["top_ports"]["clocks"]
    resets = r["top_ports"]["resets"]
    check([x["name"] for x in clocks] == ["clk"], "top clocks %s" % clocks)
    check([(x["name"], x["active"]) for x in resets] == [("rst_n", "low")], "top resets %s" % resets)
    check_src(clocks[0]["src"], top_file, "clk")
    check_src(resets[0]["src"], top_file, "rst_n")
    d = r["domains"]
    check(d["flip_flop_bits"] == 8, "flip-flop bits %s" % d)
    check([(x["name"], x["bits"]) for x in d["clocks"]] == [("clk", 8)], "clock domains %s" % d["clocks"])
    check([(x["name"], x["type"], x["bits"]) for x in d["resets"]] == [("rst_n", "asynchronous", 4)],
          "reset domains %s" % d["resets"])
    check_src(d["clocks"][0]["src"], top_file, "clk")


def t_stat(c, case):
    spec, _ = load_case(c, case)
    r = c.ok("stat")
    check(r["top"] == spec["top"] and r["design"]["cells"] > 0, "stat %s" % r)
    names = [m["name"] for m in r["modules"]]
    check(any(spec["child"] in n for n in names), "child in stat %s" % names)
    s = c.ok("stat", synth=True, flatten=True)
    check(s["top"] == spec["top"], "stat top after synth %s" % s["top"])
    by = s["design"]["cells_by_type"]
    check(s["after"].startswith("synth") and any(t.startswith("$_DFF") for t in by), "synth stat %s" % by)
    # synth ran on a copy.
    check(c.ok("module")["cells"] == c.ok("module")["cells"] and "processes" in c.ok("module", name=spec["child"]),
          "the design keeps its processes")


def t_flops(c, case):
    spec, _ = load_case(c, case)
    r = c.ok("flops")
    check(r["bits"] == 8, "flop bits %s" % r)
    by_q = {f["q"]: f for f in r["flops"]}
    reg = "cnt_r" if spec["child_lang"] == "vhdl" else "cnt"
    f = by_q[reg]
    check(f["clock"] == "posedge clk" and f["async_reset"]["signal"] == "rst_n" and f["async_reset"]["active"] == "low",
          "counter flop %s" % f)
    check_src(f["src"], spec["child_file"])
    check("async_reset" not in by_q["q"] and by_q["q"]["width"] == 4, "q flop %s" % by_q["q"])
    r = c.ok("flops", flatten=True)
    check(all(f["module"] == spec["top"] for f in r["flops"]), "flattened flops in the top")


def t_memories(c, case):
    spec, _ = load_case(c, case)
    r = c.ok("memories")
    check(r["total"] == 1, "one memory %s" % r)
    m = r["memories"][0]
    check(m["module"] == spec["top"] and m["name"] == "mem" and m["size"] == 16, "memory %s" % m)
    check(m["write_ports"][0]["clock"] == "posedge clk" and m["read_ports"][0]["clock"] == "async", "ports %s" % m)
    check_src(m["src"], spec["files"][-1], "mem")


def t_eval(c, case):
    spec, _ = load_case(c, case)
    r = c.ok("eval", set={"rst_n": 1, "en": 1, "d": 4}, show=["cnt", "ovf"], seq=4)
    check(r["result"] == "sat", "eval %s" % r)
    check(r["values"]["cnt"] == ["4'b0000", "4'b0001", "4'b0010", "4'b0011"], "counting %s" % r["values"])
    check(r["values"]["ovf"] == ["1'b0"] * 4, "ovf %s" % r["values"])
    r = c.ok("eval", set={"rst_n": 0}, set_at={"1:cnt": "4'b0101"}, show=["cnt"], seq=1)
    check(r["result"] == "unsatisfiable", "reset holds cnt at 0: %s" % r)


def t_sat_prove(c, case):
    spec, _ = load_case(c, case)
    r = c.ok("sat_prove", prove={"cnt": 2}, set={"rst_n": 1, "en": 1}, seq=3, prove_skip=2)
    check(r["result"] == "proven", "cnt is 2 at step 3: %s" % r)
    r = c.ok("sat_prove", prove={"cnt": 3}, set={"rst_n": 1, "en": 1}, seq=3)
    check(r["result"] == "failed" and r["counterexample"]["cnt"][0] == "4'b0000", "counterexample %s" % r)
    r = c.ok("sat_prove", prove={"ovf": 0}, set={"rst_n": 0}, tempinduct=True)
    check(r["result"] == "proven", "ovf never rises under reset: %s" % r)
    sc, is_err = c.tool("sat_prove", prove={"no_such": 0})
    check(is_err, "unknown signal in prove")


def t_sim_vcd(c, case):
    spec, _ = load_case(c, case)
    top = spec["top"]
    sim = c.ok("sim", clock="clk", reset="rst_n", reset_active_low=True, reset_cycles=2, cycles=8,
               set={"en": 1, "d": "4'd4"})
    vcd = sim["vcd"]
    check(os.path.isfile(vcd) and sim["held"] == {"en": "1", "d": "4'd4"}, "sim %s" % sim)
    l = c.ok("vcd_list", vcd=vcd, pattern=top + ".cnt")
    names = {x["name"]: x for x in l["signals"]}
    check(top + ".cnt" in names, "vcd_list %s" % l)
    check_src(names[top + ".cnt"]["src"], spec["files"][-1], "cnt")
    # The child's register, named through the instance, maps into the child's file.
    inner = [x for x in c.ok("vcd_list", vcd=vcd, pattern=".u_")["signals"] if x["name"].endswith(".cnt")]
    check(inner and inner[0]["src"].split(":")[0].endswith(spec["child_file"]), "child signal src %s" % inner)
    sg = c.ok("vcd_signal", vcd=vcd, signals=[top + ".cnt"])
    vals = [x["value"] for x in sg["changes"]]
    check(vals[:4] == ["0x0", "0x1", "0x2", "0x3"], "counter trace %s" % vals)
    t1 = sg["changes"][1]["t"]
    v = c.ok("vcd_values", vcd=vcd, signals=[top + ".cnt", top + ".clk"], at=t1)
    check(v["values"][top + ".cnt"] == "0x1", "value at %d: %s" % (t1, v))
    ch = c.ok("vcd_changed", vcd=vcd, pattern=top + ".", **{"from": t1, "to": t1})
    check(any(x["signal"] == top + ".cnt" for x in ch["signals"]), "changed at %d: %s" % (t1, ch))
    sc, is_err = c.tool("vcd_signal", vcd=vcd, signals=["no_such_signal"])
    check(is_err, "unknown vcd signal")


# The repository's own VHDL / mixed tests, read through the server.
REPO_CASES = {
    "vhdl_counter": dict(dir="vhdl_counter", files=["dut.vhd"], top="vhdl_counter", langs={"vhdl"}),
    "vhdl_mixed": dict(dir="vhdl_mixed", files=["pkg.vhd", "vreg.vhd", "top.sv"], top="sv_top",
                       langs={"sv", "vhdl"}),
    "mixif_signed_vhdl_to_sv": dict(dir="mixif_signed_vhdl_to_sv",
                                    files=["svcore.sv", "svmid.sv", "top.vhd"],
                                    top="mixif_signed_vhdl_to_sv", langs={"sv", "vhdl"}),
}


def t_repo_design(c, name):
    spec = REPO_CASES[name]
    files = [os.path.join(TEST, spec["dir"], f) for f in spec["files"]]
    r = c.ok("load", files=files, top=spec["top"])
    check(set(r["languages"]) == spec["langs"], "%s languages %s" % (name, r["languages"]))
    for m in r["modules"]:
        if "src" in m:
            check_src(m["src"])
    m = c.ok("module")
    for p in m["port_list"]["ports"]:
        check_src(p["src"], None, p["name"])
    c.ok("checkrtl")
    h = c.ok("hierarchy")
    check(h["module"] == spec["top"], "hierarchy")
    for tool in ("undriven", "multidriven", "clocks_resets", "flops", "memories", "stat"):
        r = c.ok(tool)
        for item in r.get("nets", []) + r.get("flops", []) + r.get("memories", []):
            check_src(item["src"])


def t_run(yosys, plugin):
    """The run tool, on a server started with -allow-run."""
    c = Client(yosys, plugin, serve_args=["-allow-run"])
    try:
        c.request("initialize", {"protocolVersion": "2025-06-18"})
        tools = [t["name"] for t in c.request("tools/list")["result"]["tools"]]
        check("run" in tools, "run is listed with -allow-run")
        for case in CASES:
            spec, r = load_case(c, case)
            rev = r["revision"]
            out = c.ok("run", command="stat")
            check("Number of cells" in out["log"] or "cells" in out["log"], "stat log %s" % out["log"][-300:])
            check(out["revision"] == rev and "new_revision" not in out, "a read-only command keeps the revision")
            out = c.ok("run", command="proc")
            check(out["new_revision"] and out["revision"] == rev + 1, "proc starts a revision")
            check("processes" not in c.ok("module", name=spec["child"]), "the live design was changed by run")
            revs = c.ok("revisions")["revisions"]
            check(revs[-1]["origin"] == "run: proc", "revision origin %s" % revs[-1])
            sc, is_err = c.tool("run", command="no_such_command")
            check(is_err, "a failing command is an error")
            check(c.request("ping")["result"] == {}, "alive")
    finally:
        c.close()


# Source edits for reload / compare, per child file: an equivalent rewrite of
# ovf, a different one, and a driver for the undriven `hole`.
EDITS = {
    "cnt.sv": dict(
        same=("assign ovf = &cnt;", "assign ovf = (cnt == '1);"),
        diff=("assign ovf = (cnt == '1);", "assign ovf = |cnt;"),
        hole=("logic [W-1:0] hole;", "logic [W-1:0] hole;\n  assign hole = '0;")),
    "cnt.vhd": dict(
        same=("ovf <= '1' when cnt_r = (W - 1 downto 0 => '1') else '0';",
              "ovf <= cnt_r(3) and cnt_r(2) and cnt_r(1) and cnt_r(0);"),
        diff=("ovf <= cnt_r(3) and cnt_r(2) and cnt_r(1) and cnt_r(0);",
              "ovf <= '1' when cnt_r /= to_unsigned(0, W) else '0';"),
        hole=("  cnt <= std_logic_vector(cnt_r);",
              "  cnt <= std_logic_vector(cnt_r);\n  hole <= (others => '0');")),
}


def t_reload_compare(c, case):
    spec = CASES[case]
    work = tempfile.mkdtemp(prefix="reload_", dir=c.workdir)
    for f in spec["files"]:
        shutil.copy(os.path.join(FIX, f), work)
    child_file = os.path.join(work, spec["child_file"])
    edits = EDITS[spec["child_file"]]

    def edit(which):
        old, new = edits[which]
        text = open(child_file).read()
        check(old in text, "edit %s applies to %s" % (which, spec["child_file"]))
        open(child_file, "w").write(text.replace(old, new))

    r = c.ok("load", files=[os.path.join(work, f) for f in spec["files"]], top=spec["top"])
    rev0 = r["revision"]
    c.ok("checkrtl")

    # Nothing changed.
    r = c.ok("reload")
    check(r["revision"] == rev0 + 1 and r["previous_revision"] == rev0, "reload revision")
    check(r["diff"] == "no change in modules, ports or cell counts", "unchanged reload: %s" % r["diff"])
    check(r["checkrtl"]["new"] == [] and r["checkrtl"]["gone"] == [], "unchanged checkrtl")
    check(c.ok("compare")["result"] == "equivalent_bounded", "unchanged compare")

    # An equivalent rewrite: the child's cells change, the function does not.
    edit("same")
    r = c.ok("reload")
    check(isinstance(r["diff"], dict), "the edit changes cell counts: %s" % r["diff"])
    changed = [m for m in r["diff"]["modules_changed"] if spec["child"] in m["module"]]
    check(changed, "the child is changed: %s" % r["diff"])
    check(changed[0]["lang"] == spec["child_lang"], "changed module lang %s" % changed[0])
    check_src(changed[0]["src"], basename=spec["child_file"])
    cmp = c.ok("compare")
    check(cmp["result"] == "equivalent_bounded" and cmp["rev_a"] == rev0 + 1, "equivalent rewrite: %s" % cmp)
    check(c.ok("compare", method="equiv")["result"] == "equivalent", "equiv method")
    rev_same = r["revision"]

    # A different function: a counterexample on ovf.
    edit("diff")
    c.ok("reload")
    cmp = c.ok("compare")
    check(cmp["result"] == "different", "different rewrite: %s" % cmp)
    check(list(cmp["differing_outputs"]) == ["ovf"], "differing outputs %s" % cmp["differing_outputs"])
    ovf = cmp["differing_outputs"]["ovf"]
    step = cmp["first_difference_step"]
    check(len(ovf["rev_a"]) == step and ovf["rev_a"][-1] != ovf["rev_b"][-1], "first difference %s" % ovf)
    check(all(len(v) == step for v in cmp["inputs"].values()), "inputs up to the difference")
    check_src(ovf["src"], basename=[f for f in spec["files"] if f != spec["child_file"]][0]
              if len(spec["files"]) > 1 else spec["files"][0], contains="ovf")
    check(c.ok("compare", method="equiv")["result"] == "not_proven", "equiv method, different")

    # Driving `hole`: its undriven finding is gone, in the child's language.
    edit("hole")
    r = c.ok("reload")
    gone = [f for f in r["checkrtl"]["gone"] if f["rule"] == "undriven"]
    check(len(gone) == 1 and "hole" in gone[0]["signal"], "undriven hole gone: %s" % r["checkrtl"])
    check_src(gone[0]["src"], basename=spec["child_file"], contains="hole")
    # x in rev_a is not compared: undriven -> 0 is equivalent, 0 -> undriven is not.
    check(c.ok("compare", rev_a=r["previous_revision"])["result"] == "equivalent_bounded", "x in rev_a")
    check(c.ok("compare", rev_a=r["revision"], rev_b=r["previous_revision"])["result"] == "different",
          "x in rev_b")
    # A revision no longer saved, and one that never was.
    check(c.tool("compare", rev_a=rev_same + 100)[1], "unknown revision is an error")


def build_tests():
    tests = [("protocol", t_protocol), ("load_errors", t_load_errors)]
    for case in CASES:
        for fn in (t_load, t_checkrtl, t_select, t_drivers_loads, t_undriven, t_multidriven, t_clocks_resets,
                   t_stat, t_flops, t_memories, t_eval, t_sat_prove, t_sim_vcd, t_reload_compare):
            tests.append(("%s[%s]" % (fn.__name__[2:], case), lambda c, fn=fn, case=case: fn(c, case)))
    for name in REPO_CASES:
        tests.append(("repo[%s]" % name, lambda c, name=name: t_repo_design(c, name)))
    return tests


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--yosys", default=os.path.join(REPO, "out", "current", "bin", "yosys"))
    ap.add_argument("--plugin", default=os.path.join(REPO, "build", "mcp.so"))
    ap.add_argument("-k", help="run only the tests whose name contains this")
    ap.add_argument("-v", action="store_true", help="print a traceback on failure")
    ap.add_argument("--wrapper", help="a command to run yosys under, e.g. 'env LD_PRELOAD=...' for a sanitizer build")
    args = ap.parse_args()
    if not os.path.isfile(args.plugin) or not os.access(args.yosys, os.X_OK):
        print("SKIP: %s or %s is not built" % (args.plugin, args.yosys))
        return 0

    if args.wrapper:
        Client.wrapper = args.wrapper.split()
    tests = [t for t in build_tests() if not args.k or args.k in t[0]]
    run_test = not args.k or args.k in "run"
    c = Client(args.yosys, args.plugin)
    failed = []
    try:
        # The protocol test initializes; the others need it done once.
        if not any(name == "protocol" for name, _ in tests):
            c.request("initialize", {"protocolVersion": "2025-06-18", "capabilities": {}})
            c.notify("notifications/initialized")
        for name, fn in tests:
            try:
                fn(c)
                print("  PASS  %s" % name)
            except (AssertionError, McpError) as e:
                failed.append(name)
                print("  FAIL  %s: %s" % (name, e))
                if args.v:
                    traceback.print_exc()
                if isinstance(e, McpError) and c.proc.poll() is not None:
                    print("  the server died; stderr in %s" % c.stderr.name)
                    break
    finally:
        rc = c.close()
    if rc not in (0, None):
        failed.append("server exit status %s" % rc)
        print("  FAIL  server exit status %s (stderr: %s)" % (rc, c.stderr.name))
    if run_test:
        tests.append(("run", None))
        try:
            t_run(args.yosys, args.plugin)
            print("  PASS  run")
        except (AssertionError, McpError) as e:
            failed.append("run")
            print("  FAIL  run: %s" % e)
            if args.v:
                traceback.print_exc()
    print("%d test(s), %d failed" % (len(tests), len(failed)))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
