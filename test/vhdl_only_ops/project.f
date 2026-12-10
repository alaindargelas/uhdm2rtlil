# The VHDL operators SystemVerilog does not have (rol / ror, nand / nor,
# abs, ??, ?= ?/= ?< ?>=), against GHDL's own synthesis.
# mod is in vhdl_mod_shift_rotate: GHDL's synthesis of it is wrong.
# top: vhdl_only_ops
# mode: uhdm-only
# ghdl: vhdl_only_ops dut.vhd -e vhdl_only_ops
# simref: ghdl_ref.v vhdl_only_ops
dut.vhd
