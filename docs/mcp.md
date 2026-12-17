# mcp_serve: an MCP server on the netlist view

`mcp_serve` is a Yosys command, built as the plugin `build/mcp.so`, that runs a
[Model Context Protocol](https://modelcontextprotocol.io) server inside yosys.
An LLM client (Claude Code, or any MCP client) uses it to read a
SystemVerilog, VHDL or mixed design through Surelog and `read_uhdm`, run the
`checkrtl` checker, and query the elaborated RTLIL: modules, ports, the
instance tree, selections and cones, the drivers and loads of a signal.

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

`load` replaces the design and starts a new revision, numbered from 1, and
saves it (`design -save mcp_rev<N>`; the last `-keep-revisions` are kept).
`revisions` lists them.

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

## Limitations

- **The `src` of an instance or of a parameterized module.** `read_uhdm`
  gives top-level instance cells no `src`, and gives a `$paramod` module the
  location of its instantiation rather than of its definition
  ([#2177](https://github.com/chipsalliance/uhdm2rtlil/issues/2177)). The
  server takes a module's language from its port declarations, which are
  right; the module's own `src` is returned as it is.
- **Source paths.** `src` attributes hold base names; the server resolves the
  base names of the files given to `load`. A file reached otherwise (an
  include, a `-f` file list) keeps its base name.
- **One design.** The server works on one design at a time, the one `load`
  made.
- **yosys must run with `-q`**, or its banner precedes the protocol on stdout.
