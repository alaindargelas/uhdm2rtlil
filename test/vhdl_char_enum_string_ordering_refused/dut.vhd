-- `v < "abc"` with v an array of a CHARACTER enumeration: the ordering
-- of a string literal of such an array is refused (#2215).
entity vhdl_char_enum_string_ordering_refused is
  port ( s : in bit; c : out boolean );
end entity;
architecture test of vhdl_char_enum_string_ordering_refused is
  type t_abc is ('a', 'b', 'c');
  type t_abc_vec is array (natural range <>) of t_abc;
  signal v : t_abc_vec(1 to 3);
begin
  v <= "abc" when s = '1' else "cab";
  c <= v < "bca";
end architecture;
