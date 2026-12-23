#!/usr/bin/env python3
"""Turn the Surelog rejections of a run_vhdl_tests.py run into Surelog issues.

A case Surelog rejects never reaches read_uhdm, so it is Surelog's to fix.
This reads every work/**/surelog.log left by the last run, classifies each
error by the VHDL construct on the source line it points at, and writes one
issue per construct -- not one per error: 11,000 cases would be thousands of
duplicates -- with its count and a few locations.

  ./surelog_issues.py            # write work/surelog_issues/*.md and a summary
  ./surelog_issues.py --file     # also open them in chipsalliance/Surelog

--file is idempotent: an issue whose exact title is already open is skipped,
so re-running after a Surelog bump only files what is new.  Errors that match
no known construct are listed under "unclassified" and never filed: read them
and add a rule to CATEGORIES.
"""

import argparse
import collections
import json
import re
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
SURELOG_SRC = REPO / "third_party" / "Surelog"
WORK = HERE / "work"
OUT = WORK / "surelog_issues"
SURELOG_REPO = "chipsalliance/Surelog"

ERR = re.compile(r"^\[(?:ERR|FAT|SNT):(\w+)\] (\S+?):(\d+):(\d+): (.*)$", re.M)

# (slug, title, description, test on (code, message, source line)).  First
# match wins, so the specific constructs come before the general ones.
I = re.I
CATEGORIES = [
    ("psl", "VHDL: PSL declarations and directives are not parsed",
     "VHDL-2008 allows PSL in architectures (`default clock is ...`, "
     "`assert always (a -> next b)`, `assume {...}`, SEREs). The grammar "
     "rejects them with syntax errors.",
     lambda c, m, s: re.search(r"default\s+clock|\b(assert|assume|cover|restrict)\s+(always|never|eventually|\{)"
                               r"|\|=>|\|->|next_e|next_a|next_event|\bsequence\b|\bproperty\b|^\s*--\s*psl", s, I)),
    ("external-names", "VHDL: external names (<<signal .a.b : t>>) are not supported",
     "VHDL-2008 external names in expressions and alias declarations.",
     lambda c, m, s: "<<" in s),
    ("protected", "VHDL: protected types are not supported",
     "Protected type declarations and bodies, objects of protected type and "
     "calls of their methods (`shared variable v : t_prot; v.get`).",
     lambda c, m, s: re.search(r"\bprotected\b", s, I)),
    ("access", "VHDL: access types, allocators and null are not supported",
     "`type p is access t`, `new t'(...)`, `new string(1 to n)`, `p.all`, "
     "comparisons with `null`, `deallocate`.",
     lambda c, m, s: re.search(r"\baccess\b|\bnew\s+\w|\bnull\b|\.all\b|deallocate", s, I)
     and c != "UH0701"),
    ("textio", "VHDL: std.textio and file objects are not supported",
     "The `line` and `text` types, file declarations and file types, "
     "`readline` / `writeline` / `read` / `write`.",
     lambda c, m, s: re.search(r"\bline\b|\btext\b|\bfile\b|textio", s, I)),
    ("generic-units", "VHDL: generic packages and subprograms, and their instantiation",
     "`package p is generic (...)`, `package q is new work.p generic map (...)`, "
     "interface packages / types / subprograms in a generic clause, and "
     "generic subprograms (`function f generic (...)`, `is new`).",
     lambda c, m, s: re.search(r"\bis\s+new\b|\bgeneric\s*\(\s*(type|package|function|procedure)\b"
                               r"|\b(package|function|procedure)\b.*\bgeneric\b", s, I)),
    ("force-release", "VHDL: force and release assignments are not supported",
     "`s <= force expr;` and `s <= release;` (VHDL-2008).",
     lambda c, m, s: re.search(r"<=\s*(force|release)\b", s, I)),
    ("attr-subtype", "VHDL: an attribute name as a range or subtype ('range, 'subtype, 'element)",
     "`variable t : std_logic_vector(m'range(1))`, `subtype s is x'subtype`, "
     "`signal y : a'element`: an attribute of an object or of an "
     "unconstrained formal where a range or a subtype is expected.",
     lambda c, m, s: c == "UH0705" and re.search(r"'(range|reverse_range|subtype|element|base)\b", s, I)),
    ("alias", "VHDL: aliases of subprograms, types and selections are not supported",
     "`alias f is \"mod\" [integer, integer return integer]`, `alias n is "
     "natural`, an alias of a slice or of a record element.",
     lambda c, m, s: re.search(r"^\s*alias\b", s, I)),
    ("fixed-float", "VHDL: fixed_pkg / float_pkg types (sfixed, ufixed, float) are not supported",
     "The IEEE fixed-point and floating-point packages are generic packages "
     "and are not in the precompiled IEEE library.",
     lambda c, m, s: re.search(r"\b(sfixed|ufixed|float\d*|fixed_pkg|float_pkg|fixed_generic|float_generic)\b", s, I)),
    ("partial-assoc", "VHDL: an indexed or sliced formal in an association list",
     "Individual association: `port map (bus(0) => a, bus(3 downto 1) => b)`, "
     "`y(n downto 1) => y`.",
     lambda c, m, s: c == "UH0701" and "=>" in s),
    ("elem-constraint", "VHDL: element and record constraints in a subtype indication",
     "`signal m : matrix(0 to 3)(7 downto 0)`, `port (o : out rec(v1(open), "
     "v2(7 downto 0)))`: a constraint on the elements of an array or of a "
     "record (VHDL-2008).",
     lambda c, m, s: c == "UH0705" and re.search(r"\w\s*\([^()]*(\([^()]*\)[^()]*)*\)\s*\(|\(\s*open\s*\)|\w\s*\(\s*\w+\s*\(", s, I)),
    ("physical", "VHDL: physical types and time values",
     "`time`, user physical types (`type freq is range ... units`), "
     "`wait for`, `after`.",
     lambda c, m, s: re.search(r"\b(time|units|delay_length)\b|\bwait\s+for\b|\bafter\b|\d\s*(fs|ps|ns|us|ms|sec|hz|khz|mhz)\b", s, I)),
    ("block", "VHDL: block statements are not supported",
     "`b : block ... begin ... end block;`, with or without a generic / "
     "port clause and map, and declarations in its declarative part.",
     lambda c, m, s: c == "UH0701" and re.search(r':\s*block\b', s, I)),
    ("mode-view", "VHDL: mode views (VHDL-2019) are not supported",
     "`view v of rec_t is ... end view;` and `port (p : view v)`.",
     lambda c, m, s: re.search(r"\bview\b", s, I)),
    ("configuration", "VHDL: configurations are not supported",
     "Configuration declarations, configuration specifications and "
     "`u : configuration work.cfg` instantiations.",
     lambda c, m, s: re.search(r"\bconfiguration\b|^\s*for\s+\w+\s*:\s*\w+\s+use\b", s, I)),
    ("selected-name", "VHDL: a selected name through a call or an indexed prefix does not resolve",
     "`rec_array(i).field`, `f(x).field`, `obj.method`, `sig.field'length`: "
     "reported as an unresolved hierarchical reference.",
     lambda c, m, s: c == "UH0725"),
    # Not filed: mostly a test compiled without the unit that declares the
    # type (PoC's T_SLV_8 without PoC.vectors), sometimes a type whose own
    # declaration was rejected for one of the reasons above.
    ("unresolved-type-mark", "VHDL: a type mark does not resolve",
     "A plain type name Surelog has no declaration for.",
     lambda c, m, s: c == "UH0705" and re.search(r'"[\w.]+"', m)),
]
NOT_FILED = {"unresolved-type-mark"}


def negative_tests():
    """The cases of expected_reject.txt (see run_vhdl_tests.py)."""
    f = HERE / "expected_reject.txt"
    if not f.exists():
        return []
    return [line.split()[0] for line in f.read_text().splitlines()
            if line.strip() and not line.startswith("#")]


def collect():
    groups = collections.defaultdict(list)   # slug -> [(file, line, src, msg)]
    sources = {}
    logs = [p for p in WORK.rglob("surelog.log") if "slpp_all" not in p.parts]
    if not logs:
        sys.exit(f"no surelog.log under {WORK}: run run_vhdl_tests.py first")
    # A negative test of expected_reject.txt is rejected on purpose: not an issue.
    negative = {WORK / re.sub(r"[^A-Za-z0-9_.\-/#]", "_", n) / "surelog.log"
                for n in negative_tests()}
    logs = [p for p in logs if p not in negative]
    for log in logs:
        try:
            text = log.read_text(errors="replace")
        except OSError:
            continue
        for code, path, line, _col, msg in ERR.findall(text):
            if path not in sources:
                try:
                    sources[path] = Path(path).read_text(errors="replace").splitlines()
                except OSError:
                    sources[path] = []
            n = int(line)
            src = sources[path][n - 1].strip() if 0 < n <= len(sources[path]) else ""
            if not src.isprintable():
                continue                      # a fuzzed / binary negative test
            slug = next((sl for sl, _t, _d, test in CATEGORIES if test(code, msg, src)),
                        "unclassified")
            try:
                rel = Path(path).resolve().relative_to(SURELOG_SRC).as_posix()
            except ValueError:
                rel = path
            groups[slug].append((rel, n, src, f"{code} {msg}"))
    return groups


def body_of(desc, hits):
    files = sorted({h[0] for h in hits})
    lines = [desc, "",
             f"Found by uhdm2rtlil's `test/VHDL` run over Surelog's own VHDL tests: "
             f"**{len(hits)} errors in {len(files)} files**.", "", "Examples:", ""]
    seen = set()
    for rel, n, src, msg in sorted(hits):
        if rel in seen:
            continue
        seen.add(rel)
        lines += [f"- `{rel}:{n}` — {msg}", "  ```vhdl", f"  {src[:160]}", "  ```"]
        if len(seen) == 8:
            break
    lines += ["", "To reproduce one: `surelog -parse -nobuiltin -elabuhdm <file>`."]
    return "\n".join(lines) + "\n"


def open_titles():
    out = subprocess.run(["gh", "issue", "list", "-R", SURELOG_REPO, "--state", "open",
                          "--limit", "1000", "--json", "title"],
                         capture_output=True, text=True, check=True).stdout
    return {i["title"] for i in json.loads(out)}


def create_issue(title, body):
    """GitHub throttles issue creation: pace it, and retry a refusal -- but
    only after checking the issue was not created by the refused call."""
    for attempt in range(4):
        time.sleep(3 if attempt == 0 else 30 * attempt)
        if attempt and title in open_titles():
            return "(created)"
        r = subprocess.run(["gh", "issue", "create", "-R", SURELOG_REPO, "--title",
                            title, "--body-file", "-"], input=body,
                           capture_output=True, text=True)
        if r.returncode == 0:
            return r.stdout.strip()
    return f"FAILED: {r.stderr.strip()[:120]}"


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--file", action="store_true",
                    help=f"open the issues in {SURELOG_REPO} (skips titles already open)")
    opt = ap.parse_args()

    groups = collect()
    OUT.mkdir(parents=True, exist_ok=True)
    for old in OUT.glob("*.md"):
        old.unlink()
    existing = open_titles() if opt.file else set()
    print(f"{'errors':>7} {'files':>6}  issue")
    for slug, title, desc, _test in CATEGORIES:
        hits = groups.get(slug)
        if not hits:
            continue
        body = body_of(desc, hits)
        (OUT / f"{slug}.md").write_text(f"# {title}\n\n{body}")
        note = ""
        if slug in NOT_FILED:
            note = "  (not filed)"
        elif opt.file:
            if title in existing:
                note = "  (already open)"
            else:
                note = "  -> " + create_issue(title, body)
        print(f"{len(hits):>7} {len({h[0] for h in hits}):>6}  {title}{note}")
    rest = groups.get("unclassified", [])
    if rest:
        kinds = collections.Counter(re.sub(r'".*"', '"_"', h[3]) for h in rest)
        with (OUT / "unclassified.md").open("w") as f:
            f.write("# Unclassified (never filed)\n\n")
            for rel, n, src, msg in sorted(rest):
                f.write(f"- `{rel}:{n}` {msg}\n      {src[:160]}\n")
        print(f"{len(rest):>7} {len({h[0] for h in rest}):>6}  unclassified, not filed:")
        for k, v in kinds.most_common(6):
            print(f"{'':>16}{v:>6}  {k[:90]}")
    print(f"\ndrafts in {OUT.relative_to(REPO)}/")
    return 0


if __name__ == "__main__":
    sys.exit(main())
