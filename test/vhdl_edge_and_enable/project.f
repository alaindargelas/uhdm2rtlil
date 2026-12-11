# A VHDL clocked process whose edge is ANDed with other terms
# (`rising_edge (clk) and en = '1'`): the edge is the clock and the rest a
# load enable.  Without it the edge call is inlined from std_logic_1164 and
# the read fails on its lookup table (`cvt_to_x01`).  Reference: GHDL.
# top: vhdl_edge_and_enable
# mode: uhdm-only
# ghdl: vhdl_edge_and_enable dut.vhd -e vhdl_edge_and_enable
# simref: ghdl_ref.v vhdl_edge_and_enable
dut.vhd
