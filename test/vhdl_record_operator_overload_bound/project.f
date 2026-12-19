# An overloaded operator on a record is a call of its function (Surelog
# #4704): read as `c.v = '1'`, against GHDL's synthesis.  Its twin
# vhdl_record_equality_predefined reads `=` between two records of one
# type, which VHDL does predefine.
# top: vhdl_record_operator_overload_bound
# mode: uhdm-only
# ghdl: vhdl_record_operator_overload_bound dut.vhd -e vhdl_record_operator_overload_bound
# simref: ghdl_ref.v vhdl_record_operator_overload_bound
dut.vhd
