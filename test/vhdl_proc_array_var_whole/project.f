# A VHDL process array variable assigned or read WHOLE (#2273): `t := (xb,
# xc, xa); q <= t;` in a clocked process.  It was made a memory, whose
# path knows only element accesses: the whole reference found no signal
# and the register it feeds was undriven.  Also an array variable written
# by a dynamic index as well as whole, with state kept across clocks.
# Reference: nvc co-sim, and test_structural.ys.
# top: vhdl_proc_array_var_whole
# mode: uhdm-only
dut.vhd
