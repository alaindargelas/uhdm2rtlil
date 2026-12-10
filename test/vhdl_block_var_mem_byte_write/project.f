# A process variable used as a byte-enabled RAM inside a VHDL `block`
# (GhdlSynth issue1780 imem), against GHDL's own synthesis.
# top: vhdl_block_var_mem_byte_write
# mode: uhdm-only
# ghdl: vhdl_block_var_mem_byte_write dut.vhd -e vhdl_block_var_mem_byte_write
# simref: ghdl_ref.v vhdl_block_var_mem_byte_write
dut.vhd
