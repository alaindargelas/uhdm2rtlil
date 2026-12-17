-- Attributes of an UNCONSTRAINED entity port take the bounds of each
-- instance's actual (#2173): `p'length` read 0.  u1 / u2 are a literal actual
-- (index subtype natural: 0 to n-1); u3 a signal actual, whose own range
-- (11 downto 4) gives 'left / 'right.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_unconstrained_port_attr_sub is
  port (p : std_logic_vector;
        d : in  std_logic_vector(7 downto 0);
        q : out std_logic_vector(7 downto 0);
        r : out std_logic_vector(7 downto 0));
end entity;
architecture a of vhdl_unconstrained_port_attr_sub is
begin
  q <= std_logic_vector(unsigned(d) + p'length);
  r <= std_logic_vector(unsigned(d) + to_unsigned(p'left * 16 + p'right, 8));
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity vhdl_unconstrained_port_attr is
  port (d  : in  std_logic_vector(7 downto 0);
        q1, q2, q3, r1, r3 : out std_logic_vector(7 downto 0));
end entity;
architecture a of vhdl_unconstrained_port_attr is
  signal s : std_logic_vector(11 downto 4);
begin
  s <= d;
  u1 : entity work.vhdl_unconstrained_port_attr_sub port map (p => "10101", d => d, q => q1, r => r1);
  u2 : entity work.vhdl_unconstrained_port_attr_sub port map (p => "10", d => d, q => q2, r => open);
  u3 : entity work.vhdl_unconstrained_port_attr_sub port map (p => s, d => d, q => q3, r => r3);
end architecture;
