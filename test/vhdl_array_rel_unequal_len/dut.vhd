-- The PREDEFINED relational operators of a one-dimensional array type
-- (std_logic_vector, bit_vector) compare by element, not by number
-- (IEEE 1076-2008 9.2.3): arrays of different lengths are never equal,
-- and the ordering is lexicographic from the left, a proper prefix being
-- the smaller.  read_uhdm zero-extended the shorter operand and compared
-- numerically: x"07" = "0111" read TRUE (#2563).  numeric_std's UNSIGNED
-- overloads compare numerically and stay so; equal lengths for contrast.
library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity vhdl_array_rel_unequal_len is
  port (a : in std_logic_vector(7 downto 0); b : in std_logic_vector(3 downto 0);
        c : in std_logic_vector(7 downto 0); bv : in bit_vector(3 downto 0); bw : in bit_vector(5 downto 0);
        y_eq, y_ne, y_lt, y_le, y_gt, y_ge, y_eq8, y_lt8, y_bv_eq, y_bv_lt, y_u_eq, y_u_lt : out std_logic);
end;
architecture r of vhdl_array_rel_unequal_len is
begin
  y_eq <= '1' when a = b else '0';
  y_ne <= '1' when a /= b else '0';
  y_lt <= '1' when a < b else '0';
  y_le <= '1' when a <= b else '0';
  y_gt <= '1' when a > b else '0';
  y_ge <= '1' when a >= b else '0';
  y_eq8 <= '1' when a = c else '0';
  y_lt8 <= '1' when a < c else '0';
  y_bv_eq <= '1' when bv = bw else '0';
  y_bv_lt <= '1' when bv < bw else '0';
  y_u_eq <= '1' when unsigned(a) = unsigned(b) else '0';
  y_u_lt <= '1' when unsigned(a) < unsigned(b) else '0';
end;
