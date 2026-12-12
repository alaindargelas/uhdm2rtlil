#!/usr/bin/env python3
"""Controllability / observability audit of a test: is it a real synthesis test?
usage: test/co_audit.py <testdir> [plugin.so] [workdir]
Reads the design (read_uhdm), flattens, opt -full, then reports
  CONST   output bits that are constant (driven by a constant, or proven
          constant by SAT over 20 cycles from a zero state)
  NOIN    output bits whose cone has no input bit
  UNOBS   input bits that reach no output
"""
import json, os, re, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
td = os.path.abspath(sys.argv[1])
plugin = os.path.abspath(sys.argv[2]) if len(sys.argv) > 2 else os.path.join(ROOT, "build", "uhdm2rtlil.so")
wd = os.path.abspath(sys.argv[3]) if len(sys.argv) > 3 else os.path.join(td, "co_audit")
Y = os.path.join(ROOT, "out", "current", "bin", "yosys")
SL = os.path.join(ROOT, "build", "third_party", "Surelog", "bin", "surelog")
os.makedirs(wd, exist_ok=True)
pf = open(os.path.join(td, "project.f")).read().splitlines()
top = next((l.split(":", 1)[1].strip() for l in pf if l.startswith("# top:")), None)
srcs = [os.path.join(td, l.strip()) for l in pf if l.strip() and not l.startswith("#")]
r = subprocess.run([SL, "-parse", "-nobuiltin"] + srcs, cwd=wd, capture_output=True, text=True)
u = os.path.join(wd, "slpp_all", "surelog.uhdm")
if not os.path.exists(u):
    print(f"{os.path.basename(td)}: SURELOG-FAIL"); sys.exit(2)
j = os.path.join(wd, "n.json")
scr = f"read_uhdm {u}; hierarchy -top {top}; proc; flatten; memory -nomap; opt -full; opt_clean; delete t:$check t:$print t:$assert; opt_clean; write_json {j}"
r = subprocess.run([Y, "-q", "-m", plugin, "-p", scr], capture_output=True, text=True)
if r.returncode:
    print(f"{os.path.basename(td)}: READ-FAIL {r.stderr.strip()[-200:]}"); sys.exit(2)
m = json.load(open(j))["modules"]
mod = m.get(top) or next(v for k, v in m.items() if k.lstrip("\\") == top)
ports = mod["ports"]
drv = {}   # bit -> list of source bits
for c in mod["cells"].values():
    ins, outs = [], []
    for p, bits in c["connections"].items():
        (outs if c["port_directions"].get(p) == "output" else ins).extend(bits)
    for b in outs:
        drv.setdefault(b, []).extend(ins)
# netnames alias the same bit ids, so connectivity is by bit id already
inbits = {}
for n, p in ports.items():
    if p["direction"] == "input":
        for i, b in enumerate(p["bits"]): inbits[b] = f"{n}[{i}]"
def cone(b, seen):
    st = [b]
    while st:
        x = st.pop()
        if x in seen or isinstance(x, str): continue
        seen.add(x)
        st.extend(drv.get(x, []))
    return seen
const, noin, used = [], [], set()
outs = []
for n, p in ports.items():
    if p["direction"] != "output": continue
    for i, b in enumerate(p["bits"]):
        name = f"{n}[{i}]"
        outs.append((n, i, len(p["bits"])))
        if isinstance(b, str):
            const.append(f"{name}={b}"); continue
        c = cone(b, set())
        ib = [x for x in c if x in inbits]
        used.update(ib)
        if not ib: noin.append(name)
# semantic constness by SAT: 8 cycles from a zero state, each output bit
satc = []
for n, i, w in outs:
    nm = f"{n}[{i}]"
    if any(x.startswith(nm + "=") for x in const) or nm in noin: continue
    sel = f"\\{n} [{i}]" if w > 1 else f"\\{n}"
    for v in ("0", "1"):
        scr2 = (f"read_uhdm {u}; hierarchy -top {top}; proc; flatten; opt; "
                f"delete t:$check t:$print t:$assert; async2sync; "
                f"sat -verify -seq 20 -set-init-zero -prove {n if w == 1 else n + '[' + str(i) + ']'} {v} -timeout 20")
        r = subprocess.run([Y, "-q", "-m", plugin, "-p", scr2], capture_output=True, text=True)
        if r.returncode == 0:
            satc.append(f"{nm}=={v}"); break
unobs = [inbits[b] for b in inbits if b not in used]
st = "OK" if not (const or noin or satc or unobs) else "WEAK"
print(f"{os.path.basename(td)}: {st}")
rc = 0 if st == "OK" else 1
for t, l in (("CONST", const), ("NOIN", noin), ("SATCONST", satc), ("UNOBS", unobs)):
    if l: print(f"   {t}: {' '.join(l[:24])}{' ...(+%d)' % (len(l)-24) if len(l) > 24 else ''}")
sys.exit(rc)
