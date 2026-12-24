-- fixed_pkg resize to a range that holds the operand's whole range: no bit
-- is lost on either side, so the default fixed_saturate / fixed_round
-- styles never act and the result is the operand sign- (sfixed) or zero-
-- (ufixed) extended above and zero-filled below.  Also the size_res
-- overload (`resize(x, t)`), and a negative-ranged signal written bit by
-- bit and read whole (its element wires start at index -2, not 0).
library ieee;
use ieee.std_logic_1164.all;
use ieee.fixed_pkg.all;

entity vhdl_fixed_resize_widen is
  port (a  : in  std_logic_vector(7 downto 0);    -- sfixed(3 downto -4)
        b  : in  std_logic_vector(3 downto 0);    -- ufixed(1 downto -2)
        c  : in  std_logic_vector(11 downto 0);   -- keeps the filled bits observable
        y1 : out std_logic_vector(11 downto 0);
        y2 : out std_logic_vector(11 downto 0);
        y3 : out std_logic_vector(5 downto 0));
end entity;

architecture rtl of vhdl_fixed_resize_widen is
  signal fa : sfixed(3 downto -4);
  signal t  : sfixed(6 downto -5);
  signal s  : ufixed(1 downto -2);
begin
  fa <= to_sfixed(a, 3, -4);
  t  <= (others => '0');
  s(1)  <= b(3);
  s(0)  <= b(2);
  s(-1) <= b(1);
  s(-2) <= b(0);
  y1 <= to_slv(resize(fa, 5, -6)) xor c;
  y2 <= to_slv(resize(fa, t)) xor (c(5 downto 0) & c(11 downto 6));
  y3 <= to_slv(resize(s, 2, -3)) xor c(11 downto 6);
end architecture;
