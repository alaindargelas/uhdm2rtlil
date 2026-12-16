library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity popcnt_dir1 is
  generic (W : integer := 8;
           CW : integer := 4);
  port (a : in std_logic_vector(2*(W)-1 downto 0);
        c : out unsigned(2*(CW)-1 downto 0));
end entity;
architecture rtl of popcnt_dir1 is
  component popcnt_gen2 is
    generic (W : integer := 8;
             CW : integer := 4);
    port (a : in std_logic_vector(2*(W)-1 downto 0);
          c : out unsigned(2*(CW)-1 downto 0));
  end component;
begin
  u0 : popcnt_gen2
    generic map (W => W, CW => CW)
    port map (a => a,
              c => c);
end architecture;
