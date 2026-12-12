# A bit of a VHDL record field, q.keep(0), as a target and as a value
# (issue #1976).  test_structural.ys proves the four outputs on two
# vectors and against GHDL's own synthesis.
# top: vhdl_record_field_bit
# mode: uhdm-only
# ghdl: vhdl_record_field_bit dut.vhd -e vhdl_record_field_bit
# simref: ghdl_ref.v vhdl_record_field_bit
dut.vhd
