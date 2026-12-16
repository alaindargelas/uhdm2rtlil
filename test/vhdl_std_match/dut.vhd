-- numeric_std STD_MATCH (#2147): equality where a '-' matches anything.
-- Inlined, its body read the match_table at a non-constant index and
-- `std_match(u, "1-1")` was constant true.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_std_match is
  port (u : in  std_logic_vector(2 downto 0);
        v : in  unsigned(3 downto 0);
        w : in  std_logic_vector(2 downto 0);
        f : out std_logic;      -- std_match(u, "1-1")
        g : out std_logic;      -- std_match(v, "-01-")   (UNSIGNED overload)
        m : out std_logic;      -- std_match(v, "1--0")
        h : out std_logic);     -- std_match(u, w)        (no '-')
end entity;

architecture rtl of vhdl_std_match is
begin
  f <= '1' when std_match(u, "1-1") else '0';
  g <= '1' when std_match(v, "-01-") else '0';
  m <= '1' when std_match(v, "1--0") else '0';
  h <= '1' when std_match(u, w) else '0';
end architecture;
