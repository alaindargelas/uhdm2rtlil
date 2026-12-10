# A `for` loop inside a VHDL process (top of the body, and in an if arm),
# against GHDL's own synthesis.
# top: vhdl_process_for_loop
# mode: uhdm-only
# ghdl: vhdl_process_for_loop dut.vhd -e vhdl_process_for_loop
# simref: ghdl_ref.v vhdl_process_for_loop
dut.vhd
