-- An `in` port with a default that the instance leaves unassociated
-- (omitted, or `=> open`) takes its default (LRM 6.5.6.3, #2214).
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_in_port_default_sub is
  port (a : in  std_logic_vector(7 downto 0);
        b : in  std_logic_vector(7 downto 0) := x"10";
        y : out std_logic_vector(7 downto 0));
end entity;
architecture rtl of vhdl_in_port_default_sub is
begin
  y <= a xor b;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity vhdl_in_port_default is
  port (a, c       : in  std_logic_vector(7 downto 0);
        y1, y2, y3 : out std_logic_vector(7 downto 0));
end entity;
architecture rtl of vhdl_in_port_default is
begin
  u1 : entity work.vhdl_in_port_default_sub port map (a => a, y => y1);             -- b omitted
  u2 : entity work.vhdl_in_port_default_sub port map (a => a, b => open, y => y2);  -- b open
  u3 : entity work.vhdl_in_port_default_sub port map (a => a, b => c, y => y3);     -- b given
end architecture;
