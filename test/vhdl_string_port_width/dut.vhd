-- An unconstrained string port takes the subtype of its actual (LRM
-- 6.5.6.3): two instances, "hello" (1 to 5) and "hi" (1 to 2), each
-- compare their string, which measured one bit before.  Surelog #4605,
-- UHDM #1285.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity strsub is
  port (p : string;
        d : in  std_logic_vector(3 downto 0);
        q : out std_logic_vector(3 downto 0));
end entity;
architecture a of strsub is
begin
  q <= std_logic_vector(unsigned(d) + 5) when p = "hello"
       else not std_logic_vector(unsigned(d) + 2);
end architecture;
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_string_port_width is
  generic (g : string := "hello");
  port (d  : in  std_logic_vector(3 downto 0);
        q1 : out std_logic_vector(3 downto 0);
        q2 : out std_logic_vector(3 downto 0));
end entity;
architecture a of vhdl_string_port_width is
begin
  u1 : entity work.strsub port map (p => g, d => d, q => q1);
  u2 : entity work.strsub port map (p => "hi", d => d, q => q2);
end architecture;
