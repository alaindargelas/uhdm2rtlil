library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity satnarrow_gen1 is
  generic (WI : integer := 8;
           WO : integer := 5);
  port (x : in signed(2*(WI)-1 downto 0);
        y : out signed(2*(WO)-1 downto 0);
        sat : out std_logic_vector(1 downto 0));
end entity;
architecture rtl of satnarrow_gen1 is
  component satnarrow_dir2 is
    generic (WI : integer := 8;
             WO : integer := 5);
    port (x : in signed(WI-1 downto 0);
          y : out signed(WO-1 downto 0);
          sat : out std_logic);
  end component;
begin
  gen_u : for i in 0 to 2-1 generate
    u : satnarrow_dir2
      generic map (WI => WI, WO => WO)
      port map (x => x(i*(WI)+(WI)-1 downto i*(WI)),
                y => y(i*(WO)+(WO)-1 downto i*(WO)),
                sat => sat(i));
  end generate;
end architecture;
