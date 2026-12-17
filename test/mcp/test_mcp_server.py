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

    def __init__(self, yosys, plugin, serve_args=(), timeout=300):
        self.timeout = timeout
        yosys, plugin = os.path.abspath(yosys), os.path.abspath(plugin)
        self.workdir = tempfile.mkdtemp(prefix="mcp_test_", dir=os.environ.get("TMPDIR"))
        self.stderr = open(os.path.join(self.workdir, "stderr.log"), "w")
        cmd = [yosys, "-q", "-m", plugin, "-p",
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
                 child_file="cnt.vhd", top_lang="vhdl", langs={"vhdl"}, multidriven=1),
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
    for name in ("load", "modules", "module", "hierarchy", "revisions", "checkrtl", "checkrtl_rules",
                 "select", "drivers", "loads"):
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


def build_tests():
    tests = [("protocol", t_protocol), ("load_errors", t_load_errors)]
    for case in CASES:
        for fn in (t_load, t_checkrtl, t_select, t_drivers_loads):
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
    args = ap.parse_args()
    if not os.path.isfile(args.plugin) or not os.access(args.yosys, os.X_OK):
        print("SKIP: %s or %s is not built" % (args.plugin, args.yosys))
        return 0

    tests = [t for t in build_tests() if not args.k or args.k in t[0]]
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
    print("%d test(s), %d failed" % (len(tests), len(failed)))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
