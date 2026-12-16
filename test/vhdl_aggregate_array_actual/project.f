# A positional aggregate as an array-of-vectors function actual (#2135):
# it was sized by the assignment target (one bit per element) and the
# function measured `return v(i)` as the whole array.
# top: vhdl_aggregate_array_actual
# mode: uhdm-only
dut.vhd
