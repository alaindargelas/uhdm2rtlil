# A VHDL clocked process written as `wait until <edge>; S` (#2020):
# Surelog hands it over as an always with no event control whose body
# starts with the wait_stmt, which the reader could not import ("Unsupported
# statement type in comb context: 69") -- no flop.
# top: vhdl_wait_until_edge
# mode: uhdm-only
# ghdl: vhdl_wait_until_edge dut.vhd -e vhdl_wait_until_edge
# simref: ghdl_ref.v vhdl_wait_until_edge
dut.vhd
