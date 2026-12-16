library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity satnarrow_dir1 is
  generic (WI : integer := 8;
           WO : integer := 5);
  port (x : in signed(WI-1 downto 0);
        y : out signed(WO-1 downto 0);
        sat : out std_logic);
end entity;
architecture rtl of satnarrow_dir1 is
  component satnarrow is
    generic (WI : integer := 8;
             WO : integer := 5);
    port (x : in signed(WI-1 downto 0);
          y : out signed(WO-1 downto 0);
          sat : out std_logic);
  end component;
begin
  u0 : satnarrow
    generic map (WI => WI, WO => WO)
    port map (x => x,
              y => y,
              sat => sat);
end architecture;
