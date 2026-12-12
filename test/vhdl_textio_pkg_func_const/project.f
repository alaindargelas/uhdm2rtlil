# A package constant valued by a function call, and TEXTIO in a clocked
# process (simulation only, skipped).  GHDL refuses the TEXTIO line
# variable for synthesis, so test_structural.ys proves the values.  See dut.vhd.
# top: vhdl_textio_pkg_func_const
# mode: uhdm-only
dut.vhd
