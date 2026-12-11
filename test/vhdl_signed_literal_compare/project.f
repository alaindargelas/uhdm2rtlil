# A VHDL string literal compared with a numeric_std SIGNED is a SIGNED of
# its own length.  Reference: GHDL.
# top: vhdl_signed_literal_compare
# mode: uhdm-only
# ghdl: vhdl_signed_literal_compare dut.vhd -e vhdl_signed_literal_compare
# simref: ghdl_ref.v vhdl_signed_literal_compare
dut.vhd
