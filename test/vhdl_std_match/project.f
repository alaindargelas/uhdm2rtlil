# numeric_std std_match with '-' don't-cares and without (#2147).  GHDL's
# synthesis rejects the UNSIGNED overload and a non-constant operand, so
# the values are proved on vectors and checked by the nvc co-sim.
# top: vhdl_std_match
# mode: uhdm-only
dut.vhd
