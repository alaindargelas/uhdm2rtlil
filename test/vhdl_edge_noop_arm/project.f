# An `if` that does nothing, with an edge test in it, is no clock (#2027).
# top: vhdl_edge_noop_arm
# mode: uhdm-only
# ghdl: vhdl_edge_noop_arm dut.vhd -e vhdl_edge_noop_arm
# simref: ghdl_ref.v vhdl_edge_noop_arm
dut.vhd
