# An overloaded operator on a record, which Surelog emits as the predefined
# operator (Surelog #4704), must be refused, not read as a comparison of
# the record's bits.  Its twin vhdl_record_equality_predefined reads `=`
# between two records of one type, which VHDL does predefine.
# top: vhdl_record_operator_overload_refused
# mode: uhdm-only
dut.vhd
