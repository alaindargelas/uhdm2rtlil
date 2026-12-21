-- A character concatenated with a string (`SOH & "ab"`) is one character
-- followed by two.  UHDM's constant folder (ExprEval) wrote the character
-- as its eight binary digits, "00000001ab", so D'length was 10 and D(2)
-- was '0' (#2384); the reader concatenates the bits itself.
entity vhdl_char_string_concat is
  port (a : in bit_vector(2 downto 0);
        y : out bit_vector(2 downto 0));
end entity;
architecture rtl of vhdl_char_string_concat is
  constant D : string := SOH & "ab";
begin
  y(0) <= a(0) when D'length = 3 else not a(0);
  y(1) <= a(1) when D(2) = 'a' else not a(1);
  y(2) <= a(2) when D(1) = SOH and D(3) = 'b' else not a(2);
end architecture;
