# A procedure's inout actual at a runtime index of a process-variable array,
# read after the edge (GhdlSynth subprg02, #2027), proved against GHDL's
# synthesis (equal to `ghdl -r` on this design).
# top: vhdl_proc_inout_array_elem
# mode: uhdm-only
# ghdl: vhdl_proc_inout_array_elem dut.vhd -e vhdl_proc_inout_array_elem
# simref: ghdl_ref.v vhdl_proc_inout_array_elem
dut.vhd
