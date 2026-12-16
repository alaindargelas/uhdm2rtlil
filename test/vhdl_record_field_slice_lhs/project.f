# A slice of a VHDL record field as an assignment target (r.data(7 downto
# 4)); test_structural.ys proves two vectors and GHDL's own synthesis.
# top: vhdl_record_field_slice_lhs
# mode: uhdm-only
# ghdl: vhdl_record_field_slice_lhs dut.vhd -e vhdl_record_field_slice_lhs
dut.vhd
