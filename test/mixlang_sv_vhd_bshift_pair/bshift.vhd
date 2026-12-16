library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity bshift is
  generic (SB : integer := 3;
           ROT : boolean := false);
  port (d : in std_logic_vector(2**SB-1 downto 0);
        amt : in unsigned(SB-1 downto 0);
        left : in std_logic;
        q : out std_logic_vector(2**SB-1 downto 0));
end entity;
architecture rtl of bshift is
  constant W : natural := 2**SB;
begin
  q <= std_logic_vector(rotate_left(unsigned(d), to_integer(amt)))  when ROT and left = '1' else
       std_logic_vector(rotate_right(unsigned(d), to_integer(amt))) when ROT else
       std_logic_vector(shift_left(unsigned(d), to_integer(amt)))   when left = '1' else
       std_logic_vector(shift_right(unsigned(d), to_integer(amt)));
end architecture;
