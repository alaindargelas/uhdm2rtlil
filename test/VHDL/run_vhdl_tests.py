#!/usr/bin/env python3
"""Read every VHDL test of the Surelog submodule through read_uhdm.

Nothing is copied: the sources are the files of third_party/Surelog
(tests/*/ and third_party/tests/*/), found through each test's own `.sl`
command file.  A test is a VHDL test when its command line -- or, for a
`-batch` test, any line of its batch file -- names a .vhd / .vhdl source.
A batch test is one CASE per line (GhdlGna, GhdlSynth, GhdlVests, NvcRegress,
NvcUnit, ...), a plain test is one case.

Each case runs Surelog with the test's own arguments, then
`read_uhdm; proc; check` in Yosys, and lands in one of:

  pass            read_uhdm read the design
  no-top          the design is empty after the read (packages only, or an
                  entity whose generic has no default, which is not an
                  implicit top): nothing was checked.  Counted only, like a
                  rejection -- never a pass
  surelog-reject  Surelog reported an error or wrote no database: the case
                  never reaches the reader (testbenches, negative tests,
                  constructs Surelog does not lower yet)
  read-fail       read_uhdm / proc / check stopped with an ERROR
  read-crash      Yosys died on a signal
  timeout         either tool ran out of time -- or, under --mem-limit-kb, of
                  memory: a few cases grow without bound, and unbounded they
                  take a 16 GB CI runner down with them

`expected.txt` lists the cases that reach the reader and do NOT pass, with
their status.  It is a ratchet in both directions: a case that starts failing
and a listed case that starts passing both make the run fail, so an entry is
removed in the commit that fixes it (`--update` rewrites the file).  A
surelog-reject is not the reader's and is only counted here; it is Surelog's,
and `--surelog-issues` / `--file-surelog-issues` turn the rejections into
Surelog issues, one per VHDL construct (surelog_issues.py).

  ./run_vhdl_tests.py                    # everything
  ./run_vhdl_tests.py GhdlSynth Neorv32  # some suites
  ./run_vhdl_tests.py -k dff             # cases whose name contains "dff"

The sweep (.github/workflows/sweep-vhdl.yml) splits the run: each shard runs
`--shard K/N --json part.json`, which only records, and one last job runs
`--report part*.json --markdown summary.md`, which prints the table and
applies the ratchet to the whole set.

`--prove` adds the *Cob variants' own correctness check.  A Cob case brings
its top-level signals out as ports, and each `check_<n>` port is TRUE when the
design computes what its source says it computes.  Each Cob case that reads
clean then has every check_<n> port proven on the read_uhdm netlist
(prove_case), and `cob_expected.txt` lists the cases whose checks do not all
prove, with the checks that fail: a second ratchet, in both directions, that
`--update` rewrites with the first.  A case that reads clean only because the
reader dropped what it computes is a read pass and a proof failure.

A timeout is a measure of the machine as much as of the reader: a case that
moves between `timeout` and another status is reported and does not fail the
run.
"""

import argparse
import concurrent.futures
import json
import os
import re
import resource
import shlex
import shutil
import signal
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
SURELOG_SRC = REPO / "third_party" / "Surelog"
SURELOG = REPO / "build" / "third_party" / "Surelog" / "bin" / "surelog"
YOSYS = REPO / "out" / "current" / "bin" / "yosys"
PLUGIN = REPO / "build" / "uhdm2rtlil.so"
EXPECTED = HERE / "expected.txt"
COB_EXPECTED = HERE / "cob_expected.txt"
WORK = HERE / "work"

VHDL_SRC = re.compile(r"\.vhdl?\b", re.I)
SURELOG_ERR = re.compile(r"^\[(ERR|FAT|SNT):", re.M)
READER_STATUSES = ("read-fail", "read-crash", "timeout")


def split_args(line):
    return shlex.split(line, comments=False)


def cases_of(sl):
    """The (name, cwd, args) cases of one Surelog test, [] if not VHDL."""
    suite = sl.stem
    args = split_args(sl.read_text())
    if "-batch" not in args:
        if not any(VHDL_SRC.search(a) for a in args):
            return []
        return [(suite, sl.parent, args)]
    batch = sl.parent / args[args.index("-batch") + 1]
    text = batch.read_text()
    if not VHDL_SRC.search(text):
        return []
    cases = []
    seen = {}
    for line in text.splitlines():
        a = split_args(line)
        if not a:
            continue
        cwd = sl.parent
        out = []
        label = None
        i = 0
        while i < len(a):
            if a[i] == "-cd" and i + 1 < len(a):
                cwd = sl.parent / a[i + 1]
                i += 2
            elif a[i] == "-l" and i + 1 < len(a):
                label = a[i + 1]
                i += 2
            else:
                out.append(a[i])
                i += 1
        if label is None:
            label = next((x for x in out if VHDL_SRC.search(x)), "case")
        label = re.sub(r"\.log$", "", label)
        name = f"{suite}/{cwd.relative_to(sl.parent).as_posix()}/{label}"
        n = seen.get(name, 0)
        seen[name] = n + 1
        if n:
            name = f"{name}#{n}"
        cases.append((name, cwd, out))
    return cases


def discover():
    cases = []
    for root in ("tests", "third_party/tests"):
        for sl in sorted((SURELOG_SRC / root).glob("*/*.sl")):
            if sl.stem == sl.parent.name:
                cases += cases_of(sl)
    return cases


MEM_LIMIT_KB = 0  # --mem-limit-kb: address space of each tool run, 0 = none
OUT_OF_MEMORY = re.compile(r"std::bad_alloc|[Oo]ut of memory|Cannot allocate memory")


def limit_memory():
    if MEM_LIMIT_KB:
        resource.setrlimit(resource.RLIMIT_AS, (MEM_LIMIT_KB * 1024,) * 2)


def run(cmd, cwd, timeout):
    """(returncode or None on timeout, output)."""
    p = subprocess.Popen(cmd, cwd=cwd, stdout=subprocess.PIPE,
                         stderr=subprocess.STDOUT, text=True, errors="replace",
                         start_new_session=True, preexec_fn=limit_memory)
    try:
        out, _ = p.communicate(timeout=timeout)
        return p.returncode, out
    except subprocess.TimeoutExpired:
        os.killpg(p.pid, signal.SIGKILL)
        p.communicate()
        return None, ""


PROOF_OK = ("proven", "no-check")


def cob_helpers():
    """Surelog's scripts/check_vhdl_cob_hand.py, for the port-range parser."""
    sys.path.insert(0, str(SURELOG_SRC / "scripts"))
    import check_vhdl_cob_hand
    return check_vhdl_cob_hand


def prove_case(name, cwd, args, out, uhdm, timeout):
    """Prove every check_<n> port of a *Cob case that read clean.

    A Cob variant brings its top-level signals out as ports, and each
    `check_<n>` port is TRUE when the design computes what the source says it
    computes.  The read_uhdm netlist (`proc; flatten; opt`, $check / $print
    deleted) must prove each one with `sat -verify` (`clk2fflogic; sat -seq 20
    -set-init-zero` when flops or memories remain), for the inputs inside
    their declared VHDL ranges -- an integer-range or enumeration `in` port is
    held in range by a wrapper, ok_<n> = !in_range or check_<n>.

    Returns "proven", "no-check" (no check port), "fails check_<n> ...",
    "vacuous ..." (the proof holds only through a combinational loop),
    "error ..." or "timeout"."""
    files = [a for a in args if a.lower().endswith((".vhd", ".vhdl"))]
    top = Path(files[-1]).name.split(".cob.")[0].lower() if files else "top"

    def yosys(script):
        rc, log = run([str(YOSYS), "-q", "-m", str(PLUGIN), "-p", script], out, timeout)
        return rc, log

    def reader(hier):
        return (f"read_uhdm {uhdm}; {hier}; proc; flatten; "
                "delete t:$check t:$print t:$assert; opt; ")

    read = reader(f"hierarchy -top {top}")
    rc, log = yosys(read + "write_json cob_top.json")
    if rc and "not found" in log:
        read = reader("hierarchy -auto-top")
        rc, log = yosys(read + "write_json cob_top.json")
    if rc is None:
        return "timeout"
    if rc:
        m = re.search(r"^ERROR: (.*)$", log, re.M)
        return "error " + (m.group(1) if m else f"exit {rc}")[:120]
    modules = json.loads((out / "cob_top.json").read_text())["modules"]
    if top not in modules:
        top = next((m for m, d in modules.items()
                    if d.get("attributes", {}).get("top")), None)
        if top is None:
            return "error no top module"
    ports = modules[top]["ports"]
    checks = sorted((p for p in ports if re.fullmatch(r"check_\d+", p)),
                    key=lambda p: int(p[6:]))
    if not checks:
        return "no-check"
    conds = []
    try:
        ch = cob_helpers()
        ranges = ch.in_ranges(ch.vhdl_text(str(cwd), files), top)
    except Exception:
        ranges = {}
    for p, b in ranges.items():
        if p not in ports or ports[p]["direction"] != "input":
            continue
        width = len(ports[p]["bits"])
        if b[0] == "enum":
            if 2 ** width > b[1]:
                conds.append(f"(\\{p}  < {width}'d{b[1]})")
        elif b[0] < 0:
            conds.append(f"($signed(\\{p} ) >= {b[0]} && $signed(\\{p} ) <= {b[1]})")
        else:
            conds.append(f"(\\{p}  >= {b[0]} && \\{p}  <= {b[1]})")
    if conds:
        decls, conns = [], []
        for p, d in ports.items():
            width = len(d["bits"])
            vec = f"[{width - 1}:0] " if width > 1 else ""
            if d["direction"] == "input":
                decls.append(f"input {vec}\\{p} ")
                conns.append(f".\\{p} (\\{p} )")
            else:
                decls.append(f"output {vec}\\cob_o_{p} ")
                conns.append(f".\\{p} (\\cob_o_{p} )")
        decls += [f"output \\ok_{c} " for c in checks]
        (out / "ok_wrap.v").write_text(
            "module cob_ok_wrap(" + ",\n  ".join(decls) + ");\n"
            + f"  \\{top}  cob_dut (" + ", ".join(conns) + ");\n"
            + "  wire cob_in_range = " + " && ".join(conds) + ";\n"
            + "".join(f"  assign \\ok_{c}  = !cob_in_range || \\cob_o_{c} ;\n"
                      for c in checks)
            + "endmodule\n")
        read = (f"read_uhdm {uhdm}; read_verilog -sv ok_wrap.v; "
                "hierarchy -top cob_ok_wrap; proc; flatten; "
                "delete t:$check t:$print t:$assert; opt; ")
        outs = {c: "ok_" + c for c in checks}
    else:
        outs = {c: c for c in checks}
    rc, log = yosys(read + "select -assert-none t:*dff* t:*dlatch* t:$mem*")
    sat = ("sat -verify" if rc == 0 else
           "clk2fflogic; sat -verify -seq 20 -set-init-zero -prove-skip 1")

    def proven(names):
        rc, log = yosys(read + sat + " " +
                        " ".join(f"-prove {outs[c]} 1" for c in names))
        if rc is None:
            raise TimeoutError
        if rc and "proof did fail" not in log:
            m = re.search(r"^ERROR: (.*)$", log, re.M)
            raise RuntimeError((m.group(1) if m else f"exit {rc}")[:120])
        return rc == 0

    try:
        if proven(checks):
            # A proof that holds only through a combinational loop proves
            # nothing: `check` names the loop.
            rc, log = yosys(read + "check")
            if "logic loop" in log:
                return "vacuous combinational loop"
            return "proven"
        return "fails " + " ".join(c for c in checks if not proven([c]))
    except TimeoutError:
        return "timeout"
    except RuntimeError as e:
        return f"error {e}"


def one_case(case, timeout, keep, prove=False):
    """(name, status, detail[, proof]): the proof only under --prove, for a
    *Cob case that read clean."""
    name, cwd, args = case
    out = WORK / re.sub(r"[^A-Za-z0-9_.\-/#]", "_", name)
    shutil.rmtree(out, ignore_errors=True)
    out.mkdir(parents=True)
    try:
        # -nocache: nothing is written beside the sources of the submodule.
        # -filterprotected: honour `-- synthesis translate_off` / `_on` (and
        # the pragma / synopsys / rtl_synthesis spellings), as the workflow
        # script does -- a synthesis read must not see simulation-only code.
        cmd = [str(SURELOG)] + args + ["-nocache", "-filterprotected", "-o", str(out)]
        # -synth, as read_sv passes it (SURELOG_SYNTH_FLAG= turns it off); a
        # .sl that already asks for it is left alone.
        for f in os.environ.get("SURELOG_SYNTH_FLAG", "-synth").split():
            if f not in cmd:
                cmd.append(f)
        rc, log = run(cmd, cwd, timeout)
        (out / "surelog.log").write_text(log)
        if rc is None:
            return name, "timeout", "surelog"
        if rc != 0 and MEM_LIMIT_KB and OUT_OF_MEMORY.search(log):
            return name, "timeout", "surelog: memory limit"
        uhdm = out / "slpp_all" / "surelog.uhdm"
        if SURELOG_ERR.search(log) or not uhdm.exists():
            return name, "surelog-reject", ""
        mods = out / "modules.txt"
        mods.unlink(missing_ok=True)
        script = f"read_uhdm {uhdm}; proc; check; tee -q -o {mods} ls"
        rc, log = run([str(YOSYS), "-q", "-m", str(PLUGIN), "-p", script],
                      out, timeout)
        (out / "yosys.log").write_text(log)
        if rc is None:
            return name, "timeout", "yosys"
        if rc != 0 and MEM_LIMIT_KB and OUT_OF_MEMORY.search(log):
            return name, "timeout", "yosys: memory limit"
        if rc == 0:
            # `ls` prints nothing at all for an empty design.
            if not (mods.exists() and "modules:" in mods.read_text()):
                return name, "no-top", ""
            if prove and name.split("/")[0].endswith("Cob"):
                return name, "pass", "", prove_case(name, cwd, args, out, uhdm, timeout)
            return name, "pass", ""
        if rc < 0:
            return name, "read-crash", signal.Signals(-rc).name
        m = re.search(r"^ERROR: (.*)$", log, re.M)
        return name, "read-fail", (m.group(1) if m else f"exit {rc}")[:160]
    finally:
        if not keep:
            shutil.rmtree(out / "slpp_all", ignore_errors=True)


def read_expected():
    exp = {}
    if EXPECTED.exists():
        for line in EXPECTED.read_text().splitlines():
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            parts = line.split(None, 2)
            exp[parts[0]] = parts[1]
    return exp


def write_expected(results, ran_all, old):
    exp = {} if ran_all else dict(old)
    reasons = {}
    for name, status, why in results:
        exp.pop(name, None)
        if status in READER_STATUSES:
            exp[name] = status
            reasons[name] = why
    with EXPECTED.open("w") as f:
        f.write("# VHDL cases of the Surelog submodule that reach read_uhdm and do not\n"
                "# pass.  A ratchet: run_vhdl_tests.py fails on a case missing here\n"
                "# that fails, and on a case listed here that passes.\n"
                "# <case> <status> [first error]\n")
        for name in sorted(exp):
            why = reasons.get(name, "")
            f.write(f"{name} {exp[name]}{' ' + why if why else ''}\n")


STATUSES = ("pass", "no-top", "surelog-reject") + READER_STATUSES


def tally(results):
    """Per-suite and total counts of each status."""
    suites = {}
    for name, status, _ in results:
        suites.setdefault(name.split("/")[0], dict.fromkeys(STATUSES, 0))[status] += 1
    total = dict.fromkeys(STATUSES, 0)
    for counts in suites.values():
        for k in STATUSES:
            total[k] += counts[k]
    return suites, total


def print_table(results):
    suites, total = tally(results)
    width = max(len(s) for s in suites) + 2
    print(f"{'suite':<{width}}" + "".join(f"{s:>16}" for s in STATUSES))
    for s in sorted(suites):
        print(f"{s:<{width}}" + "".join(f"{suites[s][k]:>16}" for k in STATUSES))
    print(f"{'total':<{width}}" + "".join(f"{total[k]:>16}" for k in STATUSES),
          flush=True)


def ratchet(results, expected, ran_all):
    """(new failures, unexpected successes, timing changes, stale entries)."""
    new_fail, fixed, timing = [], [], []
    seen = set()
    for name, status, why in results:
        seen.add(name)
        want = expected.get(name)
        got = status if status in READER_STATUSES else None
        if got == want:
            continue
        line = f"{name}: {status} {why}".rstrip()
        if "timeout" in (got, want):
            timing.append(f"{line} (listed as {want or 'passing'})")
        elif got:
            new_fail.append(line)
        else:
            fixed.append(f"{line} (listed as {want})")
    # A listed case that no longer exists (a Surelog bump renamed or dropped it).
    stale = sorted(set(expected) - seen) if ran_all else []
    return new_fail, fixed, timing, stale


def markdown(results, verdict, path, cob=None, proofs=None):
    suites, total = tally(results)
    new_fail, fixed, timing, stale = verdict

    def row(label, c):
        return (f"| {label} | {sum(c.values())} | {c['pass']} | {c['no-top']} | "
                f"{c['surelog-reject']} | {c['read-fail']} | {c['read-crash']} | "
                f"{c['timeout']} |")

    out = ["## VHDL sweep: Surelog's VHDL tests through read_uhdm", "",
           "| suite | cases | read clean | no top | rejected by Surelog | reader fail | "
           "reader crash | timeout |", "|---|---:|---:|---:|---:|---:|---:|---:|"]
    out += [row(s, suites[s]) for s in sorted(suites)]
    out += [row("**total**", total), ""]
    ok = not (new_fail or fixed or stale)
    out.append("✅ `test/VHDL/expected.txt` matches this run." if ok else
               "❌ `test/VHDL/expected.txt` does not match this run.")
    for title, items in (("New reader failures", new_fail),
                         ("Unexpected successes (remove from expected.txt)", fixed),
                         ("Listed cases that no longer exist", stale),
                         ("Timing changes (not a failure)", timing)):
        if items:
            out += ["", f"<details><summary>{title}: {len(items)}</summary>", "",
                    "```"] + items[:500] + ["```", "</details>"]
    if cob is not None:
        proofs = proofs or {}
        n = len(proofs)
        proven = sum(1 for p in proofs.values() if p == "proven")
        nocheck = sum(1 for p in proofs.values() if p == "no-check")
        out += ["", "### Cob proofs: the `check_<n>` ports of each *Cob case that reads clean", "",
                "| read clean | proven | no check port | not proven |",
                "|---:|---:|---:|---:|",
                f"| {n} | {proven} | {nocheck} | {n - proven - nocheck} |", ""]
        c_new, c_fixed, c_timing, c_stale = cob
        out.append("✅ `test/VHDL/cob_expected.txt` matches this run."
                   if not (c_new or c_fixed or c_stale) else
                   "❌ `test/VHDL/cob_expected.txt` does not match this run.")
        for title, items in (("New proof failures", c_new),
                             ("Unexpected proofs (remove from cob_expected.txt)", c_fixed),
                             ("Listed cases that were not proven", c_stale),
                             ("Proof timing changes (not a failure)", c_timing)):
            if items:
                out += ["", f"<details><summary>{title}: {len(items)}</summary>", "",
                        "```"] + items[:500] + ["```", "</details>"]
    Path(path).write_text("\n".join(out) + "\n")


def read_cob_expected():
    exp = {}
    if COB_EXPECTED.exists():
        for line in COB_EXPECTED.read_text().splitlines():
            line = line.strip()
            if line and not line.startswith("#"):
                name, _, proof = line.partition(" ")
                exp[name] = proof.strip()
    return exp


def write_cob_expected(proofs, ran_all, old):
    exp = {} if ran_all else {n: p for n, p in old.items() if n not in proofs}
    exp.update({n: p for n, p in proofs.items() if p not in PROOF_OK})
    with COB_EXPECTED.open("w") as f:
        f.write("# *Cob cases that read clean but whose check_<n> ports read_uhdm's\n"
                "# netlist does not prove (run_vhdl_tests.py --prove).  A ratchet in\n"
                "# both directions, like expected.txt.\n"
                "# <case> <fails check_<n> ... | vacuous ... | error ...>\n")
        for name in sorted(exp):
            f.write(f"{name} {exp[name]}\n")


def cob_ratchet(proofs, expected, ran_all):
    """(new failures, unexpected successes, timing changes, stale entries) of
    the proofs.  A listed case that did not read clean this run is the reader
    ratchet's business and is not reported here."""
    new_fail, fixed, timing = [], [], []
    for name, proof in sorted(proofs.items()):
        want = expected.get(name)
        got = None if proof in PROOF_OK else proof
        if got == want:
            continue
        line = f"{name}: {proof}"
        if "timeout" in (got, want):
            timing.append(f"{line} (listed as {want or 'proven'})")
        elif got:
            new_fail.append(line + (f" (listed as {want})" if want else ""))
        else:
            fixed.append(f"{line} (listed as {want})")
    stale = sorted(set(expected) - set(proofs)) if ran_all else []
    return new_fail, fixed, timing, stale


def split_proofs(rows):
    """3-tuples for the reader ratchet, {case: proof} for the Cob one."""
    return ([tuple(r[:3]) for r in rows],
            {r[0]: r[3] for r in rows if len(r) > 3})


def finish(results, opt, ran_all, proofs=None):
    """Table (unless already printed), ratchet, exit status."""
    results.sort()
    if opt.report:
        print_table(results)
    expected = read_expected()
    if opt.update:
        write_expected(results, ran_all, expected)
        print(f"\nwrote {EXPECTED.relative_to(REPO)}")
        if opt.prove:
            write_cob_expected(proofs or {}, ran_all, read_cob_expected())
            print(f"wrote {COB_EXPECTED.relative_to(REPO)}")
        return 0
    cob = None
    if opt.prove:
        cob_exp = read_cob_expected()
        cob = cob_ratchet(proofs or {}, cob_exp, ran_all and bool(proofs))
    verdict = ratchet(results, expected, ran_all)
    new_fail, fixed, timing, stale = verdict
    if opt.markdown:
        markdown(results, verdict, opt.markdown, cob, proofs)
    for title, items in (("NEW FAILURES", new_fail),
                         ("UNEXPECTED SUCCESSES -- remove them from expected.txt",
                          fixed),
                         ("LISTED CASES THAT NO LONGER EXIST", stale),
                         ("TIMING CHANGES (not a failure)", timing)):
        if items:
            print(f"\n{title} ({len(items)}):\n" + "\n".join("  " + i for i in items))
    bad = bool(new_fail or fixed or stale)
    if cob:
        c_new, c_fixed, c_timing, c_stale = cob
        n = len(proofs or {})
        proven = sum(1 for p in (proofs or {}).values() if p == "proven")
        nocheck = sum(1 for p in (proofs or {}).values() if p == "no-check")
        print(f"\nCob proofs: {n} cases read clean, {proven} proven, "
              f"{nocheck} with no check port, {n - proven - nocheck} not proven")
        for title, items in (("NEW PROOF FAILURES", c_new),
                             ("UNEXPECTED PROOFS -- remove them from cob_expected.txt",
                              c_fixed),
                             ("LISTED COB CASES THAT WERE NOT PROVEN", c_stale),
                             ("PROOF TIMING CHANGES (not a failure)", c_timing)):
            if items:
                print(f"\n{title} ({len(items)}):\n" + "\n".join("  " + i for i in items))
        bad = bad or bool(c_new or c_fixed or c_stale)
    if not bad:
        print("\nas expected")
        return 0
    return 1


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("suites", nargs="*", help="Surelog test names (default: all)")
    ap.add_argument("-k", dest="match", help="only cases whose name contains this (@FILE: the names listed in FILE)")
    ap.add_argument("-j", "--jobs", type=int, default=os.cpu_count() or 4)
    ap.add_argument("--timeout", type=int, default=300, help="seconds per tool run")
    ap.add_argument("--mem-limit-kb", type=int, default=0,
                    help="address-space limit of each tool run (KB); a run that "
                         "hits it counts as a timeout")
    ap.add_argument("--update", action="store_true", help="rewrite expected.txt")
    ap.add_argument("--keep", action="store_true", help="keep each case's database")
    ap.add_argument("--list", action="store_true", help="list the cases and stop")
    ap.add_argument("--surelog-issues", action="store_true",
                    help="after the run, draft one Surelog issue per rejected "
                         "construct (see surelog_issues.py)")
    ap.add_argument("--file-surelog-issues", action="store_true",
                    help="...and open the ones not already open in Surelog")
    ap.add_argument("--shard", metavar="K/N",
                    help="run the K-th of N equal parts of the selection")
    ap.add_argument("--json", metavar="FILE",
                    help="write the results to FILE and stop: no ratchet")
    ap.add_argument("--report", nargs="+", metavar="FILE",
                    help="run nothing: table and ratchet over these --json files")
    ap.add_argument("--partial", action="store_true",
                    help="with --report: the files do not cover every case, so a "
                         "listed case that is absent is not an error")
    ap.add_argument("--markdown", metavar="FILE",
                    help="also write the table and the ratchet verdict as markdown")
    ap.add_argument("--prove", action="store_true",
                    help="also prove the check_<n> ports of every *Cob case that "
                         "reads clean, ratcheted by cob_expected.txt")
    opt = ap.parse_args()

    if opt.report:
        results = []
        for f in opt.report:
            results += [tuple(r) for r in json.loads(Path(f).read_text())]
        results, proofs = split_proofs(results)
        return finish(results, opt, ran_all=not opt.partial, proofs=proofs)

    global MEM_LIMIT_KB
    MEM_LIMIT_KB = opt.mem_limit_kb
    for tool in (SURELOG, YOSYS, PLUGIN):
        if not tool.exists():
            sys.exit(f"missing {tool}: build the project first")

    cases = discover()
    ran_all = not opt.suites and not opt.match and not opt.shard
    if opt.suites:
        known = {c[0].split("/")[0] for c in cases}
        for s in opt.suites:
            if s not in known:
                sys.exit(f"no VHDL test named {s} in the Surelog submodule")
        cases = [c for c in cases if c[0].split("/")[0] in opt.suites]
    if opt.match and opt.match.startswith("@"):
        # `-k @FILE`: exactly the case names listed in FILE, one per line.
        names = set(Path(opt.match[1:]).read_text().split())
        cases = [c for c in cases if c[0] in names]
    elif opt.match:
        cases = [c for c in cases if opt.match in c[0]]
    if opt.shard:
        k, n = (int(x) for x in opt.shard.split("/"))
        if not 1 <= k <= n:
            sys.exit(f"--shard {opt.shard}: K must be in 1..N")
        cases = cases[k - 1::n]
    if opt.list:
        print("\n".join(c[0] for c in cases))
        return 0
    if not cases:
        sys.exit("no VHDL case selected")

    results = []
    with concurrent.futures.ThreadPoolExecutor(opt.jobs) as pool:
        futs = [pool.submit(one_case, c, opt.timeout, opt.keep, opt.prove) for c in cases]
        for i, f in enumerate(concurrent.futures.as_completed(futs), 1):
            results.append(f.result())
            if sys.stderr.isatty() and (i % 50 == 0 or i == len(futs)):
                print(f"\r{i}/{len(futs)}", end="", file=sys.stderr)
    if sys.stderr.isatty():
        print(file=sys.stderr)
    results.sort()
    if opt.json:
        Path(opt.json).write_text(json.dumps(results))
    results, proofs = split_proofs(results)
    if opt.json:
        print_table(results)
        return 0

    print_table(results)
    if opt.surelog_issues or opt.file_surelog_issues:
        print(flush=True)
        subprocess.run([sys.executable, str(HERE / "surelog_issues.py")] +
                       (["--file"] if opt.file_surelog_issues else []))

    return finish(results, opt, ran_all, proofs)


if __name__ == "__main__":
    sys.exit(main())
