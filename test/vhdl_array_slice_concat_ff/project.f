# A clocked whole-array assignment from a slice concatenation (#2164):
# `r <= r(1 to 3) & d` wrote elements 1..3 in the process body instead of
# through their flops, so the shift register was never built.
# top: vhdl_array_slice_concat_ff
# mode: uhdm-only
dut.vhd
