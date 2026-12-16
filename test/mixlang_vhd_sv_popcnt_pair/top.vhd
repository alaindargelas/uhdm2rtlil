library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_popcnt_pair is
  port (a_0 : in std_logic_vector(7 downto 0);
        c_0 : out std_logic_vector(3 downto 0);
        a_1 : in std_logic_vector(4 downto 0);
        c_1 : out std_logic_vector(2 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_popcnt_pair is
  component popcnt is
    generic (W : integer := 8;
             CW : integer := 4);
    port (a : in std_logic_vector(W-1 downto 0);
          c : out unsigned(CW-1 downto 0));
  end component;
  signal u0_c : unsigned(3 downto 0);
  signal u1_c : unsigned(2 downto 0);
begin
  c_0 <= std_logic_vector(u0_c);
  u0 : popcnt
    generic map (W => 8, CW => 4)
    port map (a => a_0,
              c => u0_c);
  c_1 <= std_logic_vector(u1_c);
  u1 : popcnt
    generic map (W => 5, CW => 3)
    port map (a => a_1,
              c => u1_c);
end architecture;
