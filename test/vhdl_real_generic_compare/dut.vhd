-- A comparison over REAL generics, `real(x) /= y` and `real(x) < y`
-- (#2163): folded in double precision with each instance's own values.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_real_generic_compare_cmp is
  generic (x : integer := 10; y : real := 10.0);
  port (a : in std_logic; ne, lt : out std_logic);
end entity;

architecture rtl of vhdl_real_generic_compare_cmp is
begin
  process (all)
  begin
    ne <= a;
    if real(x) /= y then
      ne <= not a;
    end if;
    lt <= a;
    if real(x) < y then
      lt <= not a;
    end if;
  end process;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity vhdl_real_generic_compare is
  port (a : in std_logic_vector(2 downto 0); q : out std_logic_vector(5 downto 0));
end entity;

architecture rtl of vhdl_real_generic_compare is
begin
  u0 : entity work.vhdl_real_generic_compare_cmp
    port map (a => a(0), ne => q(0), lt => q(1));
  u1 : entity work.vhdl_real_generic_compare_cmp generic map (x => 3, y => 3.5)
    port map (a => a(1), ne => q(2), lt => q(3));
  u2 : entity work.vhdl_real_generic_compare_cmp generic map (x => 4, y => 3.5)
    port map (a => a(2), ne => q(4), lt => q(5));
end architecture;
