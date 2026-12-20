-- REAL arithmetic in constants that the read must NOT refuse (#2313):
--  * integer(ceil(log2(real(N)))) over an integer generic: Surelog folds it
--    (N = 16 -> 4, N = 5 -> 3) -- the common width idiom;
--  * REAL constants nothing reads (floor(15.0/4.0)): no value is needed;
--  * an entity whose generic has no default, mapped by every instance: the
--    definition on its own is never imported.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;
entity vhdl_real_math_const_folded_cnt is
  generic (N : positive);
  port (a : in std_logic_vector(7 downto 0); q : out std_logic_vector(7 downto 0));
end entity;
architecture rtl of vhdl_real_math_const_folded_cnt is
  constant WB : integer := integer(ceil(log2(real(N))));
  constant UNUSED_A : real := floor(15.0 / 4.0);
  constant UNUSED_B : real := ceil(UNUSED_A);
begin
  -- the low WB bits of a, the rest zero
  q <= std_logic_vector(resize(unsigned(a(WB-1 downto 0)), 8));
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity vhdl_real_math_const_folded is
  port (a : in std_logic_vector(7 downto 0);
        q16, q5 : out std_logic_vector(7 downto 0));
end entity;
architecture rtl of vhdl_real_math_const_folded is
begin
  u16 : entity work.vhdl_real_math_const_folded_cnt generic map (N => 16) port map (a => a, q => q16);
  u5  : entity work.vhdl_real_math_const_folded_cnt generic map (N => 5)  port map (a => a, q => q5);
end architecture;
