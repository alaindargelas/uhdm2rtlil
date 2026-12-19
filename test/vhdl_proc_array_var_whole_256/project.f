# A 256-entry process array variable cleared WHOLE and written and read by
# a dynamic index (#2273): kept as one wire, a 2048-bit register with a
# masked write and a $shiftx read.  test_structural.ys checks a directed
# sequence against hand-computed values; nvc co-sim checks random ones.
# top: vhdl_proc_array_var_whole_256
# mode: uhdm-only
dut.vhd
