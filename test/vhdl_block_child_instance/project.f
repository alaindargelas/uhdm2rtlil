# An entity instance inside a `block` of a child entity (#2002): the child
# was imported from its DEFINITION, whose block holds no instance, and the
# instance vanished.  Reference: GHDL's synthesis.
# top: vhdl_block_child_instance
# mode: uhdm-only
# ghdl: vhdl_block_child_instance dut.vhd -e vhdl_block_child_instance
# simref: ghdl_ref.v vhdl_block_child_instance
dut.vhd
