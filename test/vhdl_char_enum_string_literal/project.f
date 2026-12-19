# A VHDL string literal of an array of a design CHARACTER enumeration
# (`type t_abc is ('a', 'b', 'c'); type t_abc_vec is array (natural range
# <>) of t_abc`) is the aggregate of the characters' enumeration literals,
# not ASCII text (#2215): as a constant's value, a concurrent and a sequential
# signal assignment, the arms of a conditional assignment, and an operand of `=` /
# `/=`, on an ascending and a descending array.  Reference: GHDL.
# An element read of the CONSTANT (`f(1) = 'a'`) is left out: Surelog folds
# it at a 0-based index (Surelog #4709).
# top: vhdl_char_enum_string_literal
# mode: uhdm-only
# ghdl: vhdl_char_enum_string_literal dut.vhd -e vhdl_char_enum_string_literal
# simref: ghdl_ref.v vhdl_char_enum_string_literal
dut.vhd
