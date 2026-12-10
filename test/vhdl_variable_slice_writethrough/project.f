# A VHDL variable written through a slice and read in the same clock,
# against GHDL's own synthesis.
# top: vhdl_variable_slice_writethrough
# mode: uhdm-only
# ghdl: vhdl_variable_slice_writethrough dut.vhd -e vhdl_variable_slice_writethrough
# simref: ghdl_ref.v vhdl_variable_slice_writethrough
dut.vhd
