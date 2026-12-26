# A null-range and a 3-element enum-indexed local as the actual of an
# unconstrained formal in a compile-time evaluated function (#2424).
# top: vhdl_func_null_range_formal
# mode: uhdm-only
# ghdl: vhdl_func_null_range_formal dut.vhd -e vhdl_func_null_range_formal
# simref: ghdl_ref.v vhdl_func_null_range_formal
dut.vhd
