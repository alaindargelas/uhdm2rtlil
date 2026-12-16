library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_satnarrow_gen is
  port (x : in signed(13 downto 0);
        y : out signed(7 downto 0);
        sat : out std_logic_vector(1 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_satnarrow_gen is
  component satnarrow is
    generic (WI : integer := 8;
             WO : integer := 5);
    port (x : in signed(WI-1 downto 0);
          y : out signed(WO-1 downto 0);
          sat : out std_logic);
  end component;
begin
  gen_u : for i in 0 to 2-1 generate
    u : satnarrow
      generic map (WI => 7, WO => 4)
      port map (x => x(i*(7)+(7)-1 downto i*(7)),
                y => y(i*(4)+(4)-1 downto i*(4)),
                sat => sat(i));
  end generate;
end architecture;
