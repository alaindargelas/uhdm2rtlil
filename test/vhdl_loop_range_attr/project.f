# `for i in x'range loop` over an unconstrained constant, a `downto` port
# and a `to` variable, against GHDL's own synthesis.
# top: vhdl_loop_range_attr
# mode: uhdm-only
# ghdl: vhdl_loop_range_attr dut.vhd -e vhdl_loop_range_attr
# simref: ghdl_ref.v vhdl_loop_range_attr
dut.vhd
