# A select of a constant declared in a process scope (`constant L :
# bit_vector := "110"; ... L(1)`, NvcRegress attr11, math_real's
# TWO_AT_MINUS): "Could not find wire 'l' for bit select".
# Reference: GHDL's synthesis.
# top: vhdl_scope_constant_select
# mode: uhdm-only
# ghdl: vhdl_scope_constant_select dut.vhd -e vhdl_scope_constant_select
# simref: ghdl_ref.v vhdl_scope_constant_select
dut.vhd
