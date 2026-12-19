# `=` / `/=` between two records of one type (predefined, LRM 9.2.3): read
# as a comparison of every field.  Twin of
# vhdl_record_operator_overload_refused.
# top: vhdl_record_equality_predefined
# mode: uhdm-only
# ghdl: vhdl_record_equality_predefined dut.vhd -e vhdl_record_equality_predefined
# simref: ghdl_ref.v vhdl_record_equality_predefined
dut.vhd
