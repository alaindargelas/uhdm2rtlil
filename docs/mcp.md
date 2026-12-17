# mcp_serve: an MCP server on the netlist view

`mcp_serve` is a Yosys command, built as the plugin `build/mcp.so`, that runs a
[Model Context Protocol](https://modelcontextprotocol.io) server inside yosys.
An LLM client (Claude Code, or any MCP client) uses it to read a
SystemVerilog, VHDL or mixed design through Surelog and `read_uhdm`, run the
`checkrtl` checker, and query the elaborated RTLIL: modules, ports, the
instance tree, selections and cones, the drivers and loads of a signal,
undriven and multiply driven nets, clocks, resets, flip-flops and memories,
small formal queries, a simulation and its waveform.

It is the **netlist side**. Source-level navigation, editing and incremental
recompilation belong to Surelog's own MCP server (`surelog-mcp`); every
object this server returns carries its `src` as an absolute `file:line.col`,
so a client can go from a netlist object to the source and back.

## Build and start

The plugin is built with the rest of the repository (`make`), next to
`uhdm2rtlil.so` and `checkrtl.so`:

```bash
make -j$(nproc)                       # builds build/mcp.so
make test-mcp                         # its tests (test/mcp/test_mcp_server.py)
```

Start it with yosys in quiet mode (`-q`): without it, yosys prints its banner
on stdout before the server starts, which is not a protocol message.

```bash
out/current/bin/yosys -q -m build/mcp.so -p mcp_serve
```

`mcp.so` loads `uhdm2rtlil.so`, `checkrtl.so` and `extract_clocks_resets.so`
from its own directory when their commands are not already loaded, so one
`-m` is enough.

Register it with Claude Code:

```bash
claude mcp add uhdm2rtlil -- $PWD/out/current/bin/yosys -q -m $PWD/build/mcp.so -p mcp_serve
```

Options of `mcp_serve` (pass them inside the `-p` string,
`-p "mcp_serve -allow-run"`):

| option | |
|---|---|
| `-allow-run` | enable the `run` tool (any yosys command); off by default |
| `-workdir <dir>` | scratch directory: Surelog output, JSON reports (default: a new directory under `$TMPDIR`) |
| `-plugin-dir <dir>` | where the companion plugins are loaded from (default: the directory of `mcp.so`) |
| `-keep-revisions <n>` | saved designs kept (default 4) |
| `-max-log <n>` | characters of log returned with an error (default 4000) |

## Protocol

JSON-RPC 2.0, one message per line on stdin / stdout (the MCP stdio
transport): `initialize`, `notifications/initialized`, `ping`, `tools/list`,
`tools/call`.  Protocol versions 2024-11-05, 2025-03-26 and 2025-06-18.

Every tool result is a JSON object, returned both as `structuredContent` and
as the text of its one content item. It always carries `revision`, the
revision of the design it was computed on. Lists are paginated: a result with
`"truncated": true` has more; ask again with `offset`. A tool that fails
returns `isError: true` with `error`, the `errors` and `warnings` of the yosys
and Surelog logs, or the end of the log. A failing yosys command -- even one
that would end a yosys script, such as a `hierarchy -check` error -- fails the
call, not the server.

stdout belongs to the protocol: what yosys and Surelog print while a tool runs
is captured and summarized in the result.

## Revisions

`load`, `reload` and a `run` that changes the design start a new revision,
numbered from 1, and save it (`design -save mcp_rev<N>`; the last
`-keep-revisions`, default 4, are kept). `revisions` lists them; `reload`
diffs against the previous one, and `compare` checks two for equivalence.

## Tools

The examples show `arguments` and the result, shortened.

### load

Read sources with Surelog (`read_sv`, in-process, Surelog `-synth`) and
elaborate them (`hierarchy -check -top`). The language of each file comes from
its extension (`.vhd` / `.vhdl` are VHDL); list VHDL packages before their
users.

| argument | |
|---|---|
| `files` | the sources |
| `top` | the top module / entity (default `hierarchy -auto-top`) |
| `defines` | `{"NAME": value}` or `["NAME=value"]` |
| `incdirs` | include directories |
| `args` | more Surelog arguments, e.g. `["-map", "libs.map"]` for VHDL libraries |
| `synth` | Surelog `-synth` (default true) |
| `uhdm` | read this `.uhdm` file (`read_uhdm`) instead of sources |
| `cwd` | base of relative paths (default: the server's directory) |
| `check` | `hierarchy -check` (default true) |
| `allow_undefined_modules` | keep instances of undefined modules as black boxes |

```json
{"files": ["test/mcp/fixtures/cnt.vhd", "test/mcp/fixtures/mx_sv_top.sv"], "top": "mx_sv_top"}
```
```json
{"revision": 1, "top": "mx_sv_top", "languages": {"sv": 1, "vhdl": 1}, "total": 2,
 "modules": [{"name": "mx_sv_top", "lang": "sv", "top": true, "src": "/.../mx_sv_top.sv:3.1-12.10",
              "ports": 9, "cells": 2, "instances": 1},
             {"name": "$paramod\\vh_cnt\\w=s32'00000000000000000000000000000100", "lang": "vhdl",
              "src": "/.../mx_sv_top.sv:9.3-10.54", "ports": 8, "cells": 6, "instances": 0, "processes": 2}]}
```

### modules, module, hierarchy

`modules {filter?, offset?, limit?}` lists the modules with their language,
src and sizes. `module {name?}` (default the top) gives its parameters, ports
(`dir`, `width`, `signed`, `src`), cell counts by type, its instances of other
modules and its memories. A parameterized module may be named by its base name
(`vh_cnt`) when it has one parameterization. `hierarchy {module?, depth?,
limit?}` is the instance tree with each instance's module and language.

```json
{"name": "vh_cnt"}
```
```json
{"revision": 1, "name": "$paramod\\vh_cnt\\w=s32'...0100", "lang": "vhdl", "parameters": {"w": "4"},
 "port_list": {"total": 8, "ports": [{"name": "clk", "dir": "input", "width": 1,
                                      "src": "/.../cnt.vhd:10.9-10.12"}, ...]},
 "cells_by_type": {...}, ...}
```

### checkrtl, checkrtl_rules

`checkrtl` runs the checker (src/plugins/checkrtl) on the live design and
returns its findings: rule, severity, module, signal, `src`, message, and for
a crossing the `source_src` / `register_src`. `assigned_in_source: true` marks
a signal the source assigns somewhere (`uhdm_src_lhs`): an undriven one is
then a driver the reader dropped, not a net the RTL never assigns.

| argument | |
|---|---|
| `rules` | rule ids, a group (`structure`, `clocks`, `dft`) or `all`; default: the default rules |
| `waivers` | a waiver file, or an inline list of `{rule, module, signal, reason, ...}` |
| `module` | check only this module |
| `public` | only signals with a public name |
| `args` | more checkrtl options (`["-testmode", "scan_en"]`, `["-sdc", "top.sdc"]`) |
| `rule`, `module_filter`, `include_waived` | which findings to list |
| `offset`, `limit` | pagination (default 50) |

```json
{"rules": ["structure"]}
```
```json
{"revision": 1,
 "summary": {"violations": 2, "waived": 0, "rules_run": 16,
             "by_rule": [{"rule": "undriven", "severity": "error", "violations": 1, "waived": 0}, ...]},
 "flip_flop_bits": 8, "total": 2,
 "findings": [{"rule": "undriven", "severity": "error", "kind": "undriven",
               "module": "$paramod\\vh_cnt\\w=...", "signal": "hole [3:0]",
               "src": "/.../cnt.vhd:20.10-20.14",
               "text": "wire has no driver (4 bits); used by: port B[0] of cell $xor$cnt.vhd:35$29 ($xor)"}, ...]}
```

`checkrtl_rules` lists the rules with their descriptions and the groups.

### select

Evaluates a yosys [selection](https://yosyshq.readthedocs.io/projects/yosys/en/latest/cmd/select.html)
and lists the objects: module, kind (`wire`, `cell`, `process`, `memory`, or
`module` for a whole module), name, src, and a wire's width and port
direction. `proc: true` runs `proc` on a copy first: before it, a register is
a process, which `%ci` / `%co` do not go through.

```json
{"expr": "*vh_cnt*/w:q %ci*", "proc": true}
```
```json
{"revision": 1, "total": 7, "objects": [{"module": "$paramod\\vh_cnt\\w=...", "kind": "wire", "name": "hole",
  "src": "/.../cnt.vhd:20.10-20.14", "width": 4}, {"module": "...", "kind": "wire", "name": "q",
  "src": "/.../cnt.vhd:13.9-13.10", "width": 4, "port": "output"}, ...],
 "expr": "*vh_cnt*/w:q %ci*", "after": "proc (on a copy)"}
```

### drivers, loads

`drivers {signal, module?, proc?}` lists what drives a wire, a bit or a slice
(`q`, `q[3]`, `q[7:4]`) in its module: cells with their output port,
processes, input ports and constants; `loads` lists the cells, processes and
output ports that read it. Both give the other names of the net (`aliases`)
and the signal's own `src`. `proc: true` answers on a copy after `proc`, where
registers are flip-flop cells.

```json
{"module": "vh_cnt", "signal": "cnt_r", "proc": true}
```
```json
{"revision": 1, "module": "$paramod\\vh_cnt\\w=...", "signal": "cnt_r", "src": "/.../cnt.vhd:19.10-19.15",
 "assigned_in_source": true, "aliases": ["cnt"], "total": 1,
 "drivers": [{"kind": "cell", "name": "$procdff$38", "type": "$adff", "port": "Q", "bits": "cnt_r",
              "src": "/.../cnt.vhd:22.3-31.15"}], "after": "proc (on a copy)"}
```

### undriven, multidriven

Both work on a copy after `proc` and, by default, `flatten` (`flatten:
false` keeps one answer per module), then `opt_clean`.

`undriven` lists the nets that are read and have no driver. Each is classed by
the `uhdm_src_lhs` attribute `read_uhdm` puts on every wire the source assigns:

- `dropped_driver`: the source assigns the net, the netlist has no driver: a
  reader defect, worth an issue;
- `never_assigned`: nothing in the source assigns it: the RTL leaves it
  undriven (CLAUDE.md lists such cases in real cores).

`class` lists only one of them. `multidriven` lists the nets with more than
one driver, and names the drivers.

```json
{}
```
```json
{"revision": 1, "dropped_driver": 0, "never_assigned": 1, "total": 1,
 "nets": [{"module": "mx_sv_top", "signal": "u_vh.hole", "bits": 4, "src": "/.../cnt.vhd:20.10-20.14",
           "class": "never_assigned"}], "after": "proc; flatten; opt_clean (on a copy)"}
```

### clocks_resets

The top-level clock and reset inputs, found on the flip-flops
(`extract_clocks_resets`, on a flattened copy), and the clock and reset
domains that checkrtl traces to their roots, with their flip-flop counts.

```json
{"revision": 1,
 "top_ports": {"clocks": [{"name": "clk", "src": "/.../mx_sv_top.sv:4.22-4.25"}],
               "resets": [{"name": "rst_n", "active": "low", "src": "/.../mx_sv_top.sv:4.27-4.32"}]},
 "domains": {"flip_flop_bits": 8,
             "clocks": [{"name": "clk", "bits": 8, "gated_bits": 0, "divided_bits": 0, "memory_write_ports": 1, ...}],
             "resets": [{"name": "rst_n", "type": "asynchronous", "bits": 4, "active_low_bits": 4, ...}],
             "unknown_clock_bits": 0, "no_reset_bits": 4}}
```

### stat, flops, memories

`stat {module?, synth?, flatten?}` gives yosys `stat` for a module and its
hierarchy; with `synth: true` it is the count after `synth -top` on a copy.
`flops {module?, flatten?}` lists the flip-flops and latches after `proc` on
a copy: Q, width, cell type, clock edge, asynchronous and synchronous reset
with value, enable, init. `memories` lists the memories with their read and
write ports and clocks.

```json
{"revision": 1, "total": 2, "bits": 8,
 "flops": [{"module": "$paramod\\vh_cnt\\w=...", "q": "cnt_r", "width": 4, "type": "$adff",
            "clock": "posedge clk", "async_reset": {"signal": "rst_n", "active": "low", "value": "0"},
            "src": "/.../cnt.vhd:22.3-31.15"}, ...]}
```

### eval, sat_prove

Small formal queries with yosys `sat`, on a copy of one module after `proc;
flatten; memory_collect; memory_map; async2sync; dffunmap` (`clk2fflogic:
true` models asynchronous resets exactly instead). Signals are named as in
the flattened module (`u_vh.cnt_r`); values are integers or Verilog constants.

| argument | |
|---|---|
| `set` | constraints on every step, `{"en": 1, "d": "4'b1010"}` |
| `set_at` | constraints on one step, `{"2:en": 0}` |
| `seq` | steps (default 1) |
| `set_init_zero` | registers start at 0 (default true; false: a free initial state) |
| `show` | signals whose values are returned, one per step |
| `timeout` | seconds (default 30) |

`eval` returns `sat` with the values, or `unsatisfiable`.
`sat_prove` takes `prove` (`{"ovf": 0}`), `prove_asserts`, `prove_skip`
(do not check the first N steps), `tempinduct` (every reachable state, by
temporal induction up to `seq` steps, default 20), and returns `proven`,
`proven_bounded`, `failed` with a `counterexample`, `inconclusive` or
`timeout`.

```json
{"set": {"rst_n": 1, "en": 1}, "show": ["cnt", "par"], "seq": 4}
```
```json
{"revision": 1, "result": "sat", "steps": 4,
 "values": {"cnt": ["4'b0000", "4'b0001", "4'b0010", "4'b0011"], "par": ["1'b0", "1'b1", "1'b1", "1'b0"]}}
```
```json
{"prove": {"cnt": 3}, "set": {"rst_n": 1, "en": 1}, "seq": 3}
```
```json
{"revision": 1, "result": "failed", "counterexample": {"cnt": ["4'b0000", "4'b0001", "4'b0010"]}, ...}
```

### sim and the waveform tools

`sim {clock?, reset?, reset_active_low?, reset_cycles?, cycles?, set?, vcd?}`
simulates the design (yosys `sim`, on a flattened copy) and writes a VCD;
`set` holds inputs at a value for the whole run, the others are `x`.

The waveform tools read any VCD, with the indexed loader of
`tools/vcd_mcp.cpp` (each file is parsed once and kept while it does not
change). A signal is a full hierarchical name, a substring of one, or
`re:<regex>`. Times are in the VCD's own units.

| tool | |
|---|---|
| `vcd_list {vcd, pattern?}` | the signals, with width and number of changes; when the trace is of the loaded design, each with the `src` of its wire |
| `vcd_signal {vcd, signals, from?, to?}` | the value changes in a window, in time order, and the values at `from` |
| `vcd_values {vcd, signals, at}` | the values at one time |
| `vcd_changed {vcd, pattern?, from?, to?}` | the signals that change in a window, by first change |

```json
{"vcd": "/.../sim_rev1.vcd", "pattern": "cnt"}
```
```json
{"revision": 1, "total": 3,
 "signals": [{"name": "mx_sv_top.cnt", "width": 4, "kind": "wire", "changes": 8, "src": "/.../mx_sv_top.sv:6.25-6.28"},
             {"name": "mx_sv_top.u_vh.cnt_r", "width": 4, "kind": "reg", "changes": 8, "src": "/.../cnt.vhd:19.10-19.15"}, ...]}
```

### run

Only with `mcp_serve -allow-run`: runs any yosys command on the live design
and returns its log. A command that changes the design (the number of
modules, cells, wires, processes or connections) starts a new revision;
`new_revision: true` forces one.

### reload

Reads the design again, with the arguments of the last `load` (any given
here replace them: `files`, `top`, ...), after the sources were edited.
It starts a revision and reports what changed from the previous one: the
modules added and removed, and for each changed module its ports and cell
counts by type. When checkrtl ran on the previous revision it runs again
with the same arguments, and the findings that are new and gone are listed.

```json
{"revision": 4, "previous_revision": 3, "top": "mx_sv_top", "languages": {"sv": 1, "vhdl": 1},
 "diff": {"modules_changed": [{"module": "$paramod\\vh_cnt\\w=...", "lang": "vhdl", "src": "/.../cnt.vhd:10.9-10.12",
                               "cells": {"$eq": "1 -> 0", "$reduce_or": "0 -> 1"}}]},
 "checkrtl": {"violations": 2, "previous_violations": 3, "new": [],
              "gone": [{"rule": "undriven", "module": "$paramod\\vh_cnt\\w=...", "signal": "hole [3:0]",
                        "src": "/.../cnt.vhd:20.10-20.14", "text": "wire has no driver (4 bits); ..."}]}}
```

The diff is structural: an edit that keeps every cell count (one constant
for another) reads `no change in modules, ports or cell counts`; `compare`
tells whether the function changed.

### compare

Checks two revisions for equivalence: by default the previous saved one
(`rev_a`) and the current (`rev_b`), their top modules or the `module` named.
Both are flattened on copies (`proc; flatten; memory_map; async2sync`), and
their undriven nets made `x`.

- `method: "sat"` (default): a miter of the two, proven with `sat` for `seq`
  cycles (default 10) from all-zero registers (`equivalent_bounded`), or by
  temporal induction with `tempinduct: true` (`equivalent`, or
  `inconclusive` when the induction does not close). A bit that is `x` in
  `rev_a` is not compared, so giving an undriven net a driver is
  equivalent, and taking one away is not. `different` comes with the
  outputs that differ and the inputs, one value per cycle up to the first
  difference, and the `src` of each output.
- `method: "equiv"`: `equiv_make` / `equiv_simple` / `equiv_induct`, which
  pair signals by name: `equivalent` or `not_proven`, with the unproven
  pairs. `not_proven` is not a proof that they differ.

Revisions whose top ports differ are `ports_differ`, without a proof.
`timeout` (default 60 s) bounds the solver.

```json
{"revision": 3, "rev_a": 2, "rev_b": 3, "module_a": "sv_top", "module_b": "sv_top", "method": "sat",
 "result": "different", "first_difference_step": 3,
 "differing_outputs": {"ovf": {"rev_a": ["1'b0", "1'b0", "1'b0"], "rev_b": ["1'b0", "1'b0", "1'b1"],
                               "src": "/.../cnt.sv:27.22-27.25"}},
 "inputs": {"rst_n": ["1'b0", "1'b1", "1'b1"], "en": ["1'b0", "1'b1", "1'b0"], ...}}
```

### revisions

The revisions of the session, with what made each one.

## Language support

Every tool works on the RTLIL that `read_uhdm` produces, the same for every
source language, and is tested on SystemVerilog, VHDL and mixed designs in
both directions (an SV top over a VHDL child, a VHDL top over an SV child) by
`test/mcp/test_mcp_server.py`:

| tool | SV | VHDL | SV top, VHDL child | VHDL top, SV child |
|---|---|---|---|---|
| load, modules, module, hierarchy, revisions | yes | yes | yes | yes |
| checkrtl, checkrtl_rules | yes | yes | yes | yes |
| select | yes | yes | yes | yes |
| drivers, loads | yes | yes | yes | yes |
| undriven, multidriven | yes | yes | yes | yes |
| clocks_resets | yes | yes | yes | yes |
| stat, flops, memories | yes | yes | yes | yes |
| eval, sat_prove | yes | yes | yes | yes |
| sim, vcd_list, vcd_signal, vcd_values, vcd_changed | yes | yes | yes | yes |
| run | yes | yes | yes | yes |
| reload, compare | yes | yes | yes | yes |

## Limitations

- **The `src` of an instance or of a parameterized module.** `read_uhdm`
  gives top-level instance cells no `src`, and gives a `$paramod` module the
  location of its instantiation rather than of its definition
  ([#2177](https://github.com/chipsalliance/uhdm2rtlil/issues/2177)). The
  server takes a `$paramod` module's language and `src` from its port
  declarations, which are in the defining file: its `src` is the first
  port's line, the module or entity header, not the `module` keyword.
- **Source paths.** `src` attributes hold base names; the server resolves the
  base names of the files given to `load`. A file reached otherwise (an
  include, a `-f` file list) keeps its base name.
- **One design.** The server works on one design at a time, the one `load`
  made.
- **Formal queries are on one flattened module**, with asynchronous resets
  made synchronous unless `clk2fflogic`, and are bounded by `timeout`. A
  `proven` without `tempinduct` holds for the `seq` steps checked, not for
  every state.
- **`sim` drives only the clock, the reset and `set`**; other inputs are `x`.
- **VCD times** are the file's raw units; its `$timescale` is not applied.
- **Reader defects** show through every tool, since they work on what
  `read_uhdm` produced: a VHDL aggregate compared with a vector,
  `x = (others => '1')`, is read as `x = 1`
  ([#2178](https://github.com/chipsalliance/uhdm2rtlil/issues/2178)).
- **yosys must run with `-q`**, or its banner precedes the protocol on stdout.
