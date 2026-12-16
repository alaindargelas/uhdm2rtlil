library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity gray2bin_pair1 is
  generic (W : integer := 6);
  port (g_0 : in std_logic_vector(W-1 downto 0);
        b_0 : out std_logic_vector(W-1 downto 0);
        g_1 : in std_logic_vector((2*W)-1 downto 0);
        b_1 : out std_logic_vector((2*W)-1 downto 0));
end entity;
architecture rtl of gray2bin_pair1 is
  component gray2bin is
    generic (W : integer := 6);
    port (g : in std_logic_vector(W-1 downto 0);
          b : out std_logic_vector(W-1 downto 0));
  end component;
begin
  u0 : gray2bin
    generic map (W => W)
    port map (g => g_0,
              b => b_0);
  u1 : gray2bin
    generic map (W => 2*W)
    port map (g => g_1,
              b => b_1);
end architecture;
