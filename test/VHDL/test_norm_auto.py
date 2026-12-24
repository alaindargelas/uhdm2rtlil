#!/usr/bin/env python3
"""Unit check of run_vhdl_tests.norm_auto: a Yosys auto name's C++ line is N,
so a ratchet row survives an edit of the file that made the name."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import run_vhdl_tests as r

cases = [
    ("Conflicting init values for signal 1'0 ($auto$process.cpp:495:build_check_cell$2 = 1'1 != 1'0).",
     "Conflicting init values for signal 1'0 ($auto$process.cpp:N:build_check_cell$2 = 1'1 != 1'0)."),
    ("Y port signal $auto$rtlil.cc:3333:Mux$8 already driven",
     "Y port signal $auto$rtlil.cc:N:Mux$8 already driven"),
    ("logic loop through $mux cell `\\x.$auto$expression.cpp:20065:import_bit",
     "logic loop through $mux cell `\\x.$auto$expression.cpp:N:import_bit"),
    # Source locations of the design, and truncated names, stay as they are.
    ("Cell $mux$conc.cob.vhd:25$5 Y port", "Cell $mux$conc.cob.vhd:25$5 Y port"),
    ("i_addsub_cy.$auto$process.cp", "i_addsub_cy.$auto$process.cp"),
]
bad = 0
for text, want in cases:
    got = r.norm_auto(text)
    if got != want:
        bad += 1
        print(f"FAIL: {text!r}\n  got  {got!r}\n  want {want!r}")
# The two lines a C++ edit gives one row compare equal.
a = "error ($auto$process.cpp:495:build_check_cell$2 = 1'1 != 1'0)."
b = "error ($auto$process.cpp:497:build_check_cell$2 = 1'1 != 1'0)."
if r.norm_auto(a) != r.norm_auto(b):
    bad += 1
    print("FAIL: :495 and :497 differ after norm_auto")
print("norm_auto: ok" if not bad else f"norm_auto: {bad} failure(s)")
sys.exit(1 if bad else 0)
