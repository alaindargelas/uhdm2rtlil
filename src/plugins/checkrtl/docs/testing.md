# checkrtl: Tests and sweeps

[Back to the checkrtl README](../README.md)

- [Sweep over the repository's tests](#sweep-over-the-repositorys-tests)
- [Large cores](#large-cores)
- [Regression on the top cores](#regression-on-the-top-cores)

## Sweep over the repository's tests

```
cd test && python3 checkrtl_sweep.py --jobs 16     # writes build/checkrtl_sweep/
python3 checkrtl_sweep.py --report-only            # print the last run again
```

For each test it runs Surelog, `read_uhdm`, `hierarchy -check`, `checkrtl
-json` and Yosys `check`, then `flatten; proc; check` as a second opinion on
loops, without writing into the test directories. It then
compares each finding with the RTL source by text (is the identifier assigned,
is it named more than once, is it a loop variable) to rank findings for a
human, and records where `checkrtl` and `check` disagree.

Outputs: `results.tsv` (one line per test), `findings.jsonl` (one line per
finding, with the cross-check fields), `summary.txt`.

The sweep checks itself too. Every test directory has a `checkrtl.expected`:
the report `checkrtl` prints for that design. With `--strict`, a test whose
report differs fails, and the differences are written to
`build/checkrtl_sweep/deviations.txt`. Look at them; if the new reports are
right, record them, and if not, fix the code:

```
python3 checkrtl_sweep.py --strict                          # run and compare
python3 checkrtl_sweep.py --report-only --update-expected   # accept the last run
```

A change to the frontend that changes what a design looks like in RTLIL can
change a report: the same rule applies.

`.github/workflows/checkrtl.yml` runs the unit tests and then the sweep with
`--strict` on every push to main and on pull requests that touch the sources
or the tests. It fails when `checkrtl` crashes or times out on a design, when
a report is not the expected one, or when its loops or multiple drivers and
Yosys's differ on a test that `test/checkrtl_sweep_expected.txt` does not
list.

## Large cores

`test/checkrtl_cores.py` runs every rule on a few large designs, each with
its own directory under `test/checkrtl_cores/`: a `config.json` (top module,
file list, and optionally Surelog flags, a constraint file and a waiver
file) and the report the run must produce, `checkrtl.expected`. It prints
the wall-clock time and peak memory of Surelog and of the yosys run
(`read_uhdm`, `hierarchy`, `checkrtl -mt max`), and fails when a report is
not the expected one; `--update` records the new reports. The workflow
`checkrtl-cores.yml` runs it every night.

| Core | Surelog | read + check | Findings |
|---|---|---|---|
| OpenTitan Earlgrey, `top_earlgrey` (7,891 instances, 77,900 flip-flop bits), with `earlgrey.sdc` and `waivers.json` | 14 s, 1.7 GB | 41 s, 2.6 GB | 1,368, and 1,168 waived |
| BlackParrot, `bp_unicore` | 47 s, 7.7 GB | 64 s, 6.1 GB | 707 |

(32 threads, 2026-12-02.) The Earlgrey waiver file is an example of waivers
by source: ten waivers cover 1,168 findings (the data and the Gray-coded
pointers of the asynchronous FIFOs, static configuration registers, values
held by a handshake).

## Regression on the top cores

`test/checkrtl_regression.py` runs `checkrtl -rule all` on the top module of
every core the repository sweeps, and records what it finds and what it
costs. It does not compare reports line by line as the two tests above do:
it is there to see, core by core, that the checker still runs, how many
violations it reports, and how much time and memory it takes.

### The cores

`test/checkrtl_regression/cores.json` has one entry per core, of one of five
kinds:

| Kind | Sources | Examples |
|---|---|---|
| `test` | a test directory of the repository | Ibex, rp32 |
| `cva6` | `test/cva6_equiv`, one configuration package | the four CVA6 configurations |
| `core` | a directory of `test/checkrtl_cores`, with its constraint and waiver files | Earlgrey and BlackParrot from the Surelog submodule |
| `chip` | a chip fetched at a pinned commit, with the file list of `test/caliptra_chip` or `test/pavona_chips` | Caliptra, Pavona Egret and Dragonfly |
| `ext` | one module of a family of `test/ext_ip`: the repository is fetched at the commit of the family's manifest (and its RTL generated, for the Chisel, SpinalHDL and Bender families), and `ext_flow.py --uhdm-only` builds the source closure of the module and runs Surelog | VeeR, BlackParrot, BOOM, XiangShan, OpenPiton, the PULP libraries |

To add a core, add an entry; for an `ext` core, the family and the module.
`"blackboxes": true` keeps the cells the design does not define (a technology
clock gate, a macro) as black boxes, where the run otherwise stops on them.

### A run

```
python3 test/checkrtl_regression.py [core ...] [--jobs N] [--fresh] [--out DIR]
```

For each core: fetch, Surelog, then yosys with `read_uhdm`, `hierarchy
-check -top <top>` and `checkrtl -rule all -mt max -json`. The UHDM of an
earlier run is reused unless `--fresh` is given (the elaboration cost shown
is then the recorded one, marked `*`). `--rules` changes the rules, `--mt`
the threads, `--timeout` the limit of each step, and `--mem-limit-mb` puts an
address-space limit on each tool, so that a core that needs more memory than
the machine has fails alone.

On stdout, a line per core as it finishes, then the table:

```
core      top               status  flip-flop bits  violations  waived  elab s  elab MB  check s  check MB  against the record
--------  ----------------  ------  --------------  ----------  ------  ------  -------  -------  --------  ------------------
ibex      ibex_top          ok               2,050         367       0       2      361        0       128  same
veer-el2  el2_veer_wrapper  ok              22,892       1,232       0       9    1,320       13     2,732  same
--------  ----------------  ------  --------------  ----------  ------  ------  -------  -------  --------  ------------------
2 of 2 checked                              24,942       1,599       0      11    1,320       13     2,732
```

`elab` is Surelog; `check` is the yosys process (`read_uhdm`, `hierarchy`,
`checkrtl`); the memory is the peak resident size of the process. In
`<out>/results.json` each core also has the violations of each rule, the
modules, instances and clock domains, the time of `checkrtl` alone, and the
reason of a failure. `--json` prints that file on stdout after the table,
`--md FILE` appends the table in Markdown to a file. `<out>/<core>/` keeps
`checkrtl.report`, `checkrtl.json`, `yosys.log` and `surelog.log`.

The largest cores need 20 to 40 GB (the Surelog elaboration of the
XiangShan top, the check of Caliptra): run a full sweep on a machine that
has them, and under a memory guard.

### The record

`test/checkrtl_regression/results.json` holds the rows of a full local run,
and `results.md` the same as tables: the cores, the violations per rule, and
the nightly rotation. A run compares each of its cores with its recorded
row:

| | |
|---|---|
| `same` | checked, same numbers of violations and of waived ones |
| `+N violations` | checked, the numbers changed: shown, and a failure only with `--strict` |
| `fixed`, `new` | checked, and recorded as failing or not recorded |
| `known failure` | fails, and is recorded as failing (with the reason) |
| `REGRESSION` | fails, and is recorded as checked: the run exits with an error |

`--update` records the rows of the run (the cores that were not run keep
theirs) and writes `results.md` again. Times and memory are those of the
machine of the run, so update the record from one machine.

### The nightly workflow

`.github/workflows/checkrtl-regression.yml` builds the project once, then
runs the script on a hosted runner (16 GB). Only the cores whose recorded
peak is under 10 GB run there (`--max-mb`; the margin is for the address
space, which the workflow limits to 15 GB with `--mem-limit-mb` so that a
core that grew fails alone); they are split over seven nights
of about equal recorded run time, the longest cores first, each to the
lightest night, so that a week covers them all:

```
python3 test/checkrtl_regression.py --plan           # the rotation
python3 test/checkrtl_regression.py --night auto     # tonight's share
python3 test/checkrtl_regression.py --night 3        # Wednesday's
```

The table of the night is in the job summary, and `results.json`, the
reports and the logs are kept as an artifact. The job fails when a core that
is recorded as checked fails. It can also be started by hand, for named
cores, for one night or for the seven at once (`night: all`, one job per
night), and called from another workflow (`workflow_call`) with the same
inputs. The cores that do not fit a hosted runner are listed at the end of
`results.md`; they are run from a workstation.
