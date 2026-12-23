-- A process constant of a CHARACTER-indexed array of characters,
-- initialised by a string literal (GhdlVests tc1075): the literal holds its
-- LEFT character at the MSB, and c1('A') was read as bit 65 of the value.
-- The bound 'H' is also a std_logic literal and reached the model as one.
entity vhdl_char_indexed_string_constant is
  port (k : in character;
        check_1, check_2, check_3, check_4 : out boolean);
end entity;
architecture test of vhdl_char_indexed_string_constant is
begin
  process (all)
    type cstring is array (character range <>) of character;
    constant c1 : cstring('A' to 'H') := "BCDEFGHA";
    constant c2 : cstring('A' to 'H') := "CDEFGHAB";
  begin
    check_1 <= c1('A') = 'B' and c1('H') = 'A';
    check_2 <= c2(c1('A')) = 'D';
    check_3 <= k < 'A' or k > 'H' or
               character'pos(c1(k)) = character'pos(k) + 1 - 8 * boolean'pos(k = 'H');
    check_4 <= c1('D') = 'E';
  end process;
end architecture;
