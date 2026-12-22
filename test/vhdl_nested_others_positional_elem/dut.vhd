-- A nested fill whose element is a POSITIONAL aggregate:
-- (others => (a, b)) on an array of a constrained array type.  Each row's
-- first element is a, its second b; the rows came out mirrored.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_nested_others_positional_elem is
  port (a, b : in  std_logic_vector(3 downto 0);
        y1, y2, y3 : out std_logic_vector(3 downto 0));
end entity;

architecture rtl of vhdl_nested_others_positional_elem is
  type u4_vec is array (natural range <>) of unsigned(3 downto 0);
  type grid is array (1 to 3) of u4_vec(1 to 2);
  constant K : grid := (others => (x"3", x"C"));
  signal s : grid;
begin
  s <= (others => (unsigned(a), unsigned(b)));
  y1 <= std_logic_vector(s(1)(1) xor K(1)(2));   -- a xor C
  y2 <= std_logic_vector(s(3)(2) + K(2)(1));     -- b + 3
  y3 <= std_logic_vector(s(2)(1) - s(2)(2));     -- a - b
end architecture;
