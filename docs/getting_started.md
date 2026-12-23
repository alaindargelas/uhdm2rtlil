# Getting started

Prerequisites, build, and the two commands the plugin adds to Yosys.  Back to
the [README](../README.md).


**Version.** The project version tracks the Yosys release it is built against — `project(uhdm2rtlil VERSION 0.70)` for Yosys 0.70.  A plugin is only ever loaded by the Yosys it was compiled for, so a single number names the pairing.

## Prerequisites
- GCC ≥ 11 (C++20; the bundled Yosys v0.70 and its built-in `read_slang` frontend require it)
- CMake **3.28 – 3.31** (≥ 3.28 for the bundled slang library; CMake 4.x is rejected by
  Surelog/UHDM's capnproto — `pip install 'cmake==3.31.6'` on ubuntu-22.04)
- Python 3.8+
- Standard development tools (make, bison, flex)
- Verilator (used by `test/test_sim_equivalence.py` to co-simulate
  the original SV against the UHDM-derived netlist for tests where
  the Yosys Verilog frontend can't parse the source — see
  [Verilator-based simulation equivalence](testing.md#verilator-based-simulation-equivalence-check))

On Debian / Ubuntu:
```bash
sudo apt-get install -y \
    build-essential cmake git python3 python3-pip pkg-config \
    libssl-dev zlib1g-dev libtcmalloc-minimal4 uuid-dev tcl-dev \
    libffi-dev libreadline-dev bison flex libfl-dev libunwind-dev \
    libgoogle-perftools-dev ccache help2man
```

`test/test_sim_equivalence.py` needs **Verilator 5.x** (5.020+) for SVA
parsing.  Ubuntu 24.04's stock `verilator` package is recent enough;
on older distros (22.04 ships 4.038) build from source:

```bash
git clone --depth=1 -b v5.048 https://github.com/verilator/verilator.git
cd verilator
autoconf
./configure --prefix=/usr/local
make -j$(nproc)
sudo make install
verilator --version  # confirm: "Verilator 5.048 ..."
```

## Build
```bash
# Clone, then check out the sources and submodules without the tests
git clone --filter=blob:none --sparse https://github.com/chipsalliance/uhdm2rtlil.git
cd uhdm2rtlil
make checkout

# Configure git hooks (prevents committing files >10MB)
git config core.hooksPath .githooks

# Build everything (Surelog, Yosys, UHDM Frontend)
make
```

`make checkout` leaves the tests out: this repository's `test/` directory
(except the README's three example designs, `simple_counter`,
`vhdl_counter` and `vhdl_mixed`, and `techmap_signed_shift.v`, which the
build installs), and Surelog's regression tests
(`third_party/Surelog/tests/` and `third_party/Surelog/third_party/tests/`,
most of Surelog's size).  Every submodule is a partial clone: file contents
are fetched only for the files checked out.  That is enough to build,
install and use the plugin.  It needs git 2.35 or newer.

Running the tests needs the **developer checkout**:

```bash
make checkout-dev    # everything; `make checkout` switches back
```

This covers every test target (`make test`, `make test-all`, ...; they say
so when the tests are missing), `test/VHDL/run_vhdl_tests.py` (it finds
Surelog's VHDL cases through their `.sl` command files under
`third_party/Surelog/third_party/tests/`), the
`test/checkrtl_cores/black_parrot` file list and the sweeps.

A `git clone --recursive` is also a developer checkout, and that is what the
CI uses.  VHDL designs need the precompiled IEEE library
(`build/third_party/Surelog/bin/pkg/ieee/ieee.uhdm`), which `make` builds;
its sources, `third_party/Surelog/third_party/IEEE/`, are in both checkouts.

## Basic usage

The plugin (`build/uhdm2rtlil.so` after `make`; every command below runs from the repository root) registers two Yosys commands for getting
SystemVerilog into RTLIL:

| Command | Input | Surelog run | Intermediate `.uhdm` |
|---------|-------|-------------|----------------------|
| **`read_sv`**   | SystemVerilog source(s) + Surelog flags | in-process | no — fully in-memory |
| **`read_uhdm`** | a pre-generated `.uhdm` file             | separate / earlier | yes |

### `read_sv` — compile SystemVerilog directly (recommended)

Runs the Surelog compiler **in-process** and imports the elaborated in-memory
UHDM design straight to RTLIL, without writing or re-reading a `.uhdm` file.
All arguments are forwarded to Surelog verbatim, exactly as if it were the
`surelog` executable:

```bash
# From the repository root; test/simple_counter/dut.sv is one of the regression tests.
./out/current/bin/yosys -m build/uhdm2rtlil.so \
  -p "read_sv -parse -nobuiltin test/simple_counter/dut.sv; synth -top simple_counter"

# Multi-file / flags work just like the surelog CLI:
#   read_sv -parse -nobuiltin a.sv b.sv +incdir+inc -DWIDTH=8 -top mytop
```

`read_sv` forces parse + elaborate + in-memory UHDM elaboration on and `.uhdm`
file writing off.  Pass any Surelog flag as usual; `-nobuiltin` is recommended
to skip Surelog's built-in classes.  Plugin-only options (consumed, not passed
to Surelog): `-uhdm_debug`, `-formal`, `-keep_names`, `-allow-undefined-modules`.

### `read_uhdm` — read a pre-generated UHDM file

Useful when the UHDM database was produced by a separate Surelog run (e.g. the
test workflow, or for caching/debugging the `.uhdm`):

```bash
# Step 1: Generate UHDM from SystemVerilog (writes ./slpp_all/surelog.uhdm)
./build/third_party/Surelog/bin/surelog -parse -d uhdm test/simple_counter/dut.sv

# Step 2: Read the UHDM file with the frontend
./out/current/bin/yosys -m build/uhdm2rtlil.so \
  -p "read_uhdm slpp_all/surelog.uhdm; synth -top simple_counter"
```

Options: `-debug`, `-formal`, `-keep_names`, `-allow-undefined-modules`,
`-simonly-poison`, `-require-outputs <list>`.  An
instance of a module that has no definition is REFUSED by default, with the
modules named (Surelog only warns and would hand over an empty cell); the flag
keeps such instances as blackbox cells for a design read file by file, which
is what `read_verilog` does.

A value read_uhdm does not build -- simulation-only state such as a run-time
`'image` / `to_string`, `now` or an access-type allocator -- REFUSES the read
when the design reads it.  `-simonly-poison` opts out of that refusal for
those values: each one the design reads becomes a poison cell (an instance of
a blackbox `uhdm_poison_w<width>`), and the `uhdm_poison` pass, run after
`hierarchy` and `proc`, follows it to the top's outputs, warns for each output
it reaches (naming the construct and its issue) and replaces it by `x`:

```bash
yosys -m build/uhdm2rtlil.so -p "read_uhdm -simonly-poison -require-outputs check_2 slpp_all/surelog.uhdm;
  hierarchy -top top; proc; uhdm_poison; flatten; opt; sat -verify -prove check_2 1"
```

`uhdm_poison` fails if the value reaches a REQUIRED output: those listed with
`-require-outputs <a>,<b>` (on `read_uhdm` or on the pass itself), or every
output of the top when no list is given.  Until the pass runs, the poison
cells stay in the netlist and `sat` / `abc` refuse them, so an output is never
silently X.  A compile-time function evaluation that comes out X (an
operation the evaluator does not model, or past its step budget) is not
simulation-only state: the read is refused whenever an observable sink (an
output, a child instance, a memory write or an assertion) reads it, with or
without the option (#2305).

### Using the test workflow
```bash
cd test
bash test_uhdm_workflow.sh simple_counter
```
