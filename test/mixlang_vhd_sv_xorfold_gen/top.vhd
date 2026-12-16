library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_xorfold_gen is
  port (a : in std_logic_vector(23 downto 0);
        y : out std_logic_vector(7 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_xorfold_gen is
  component xorfold is
    generic (W : integer := 4;
             K : integer := 3);
    port (a : in std_logic_vector(W*K-1 downto 0);
          y : out std_logic_vector(W-1 downto 0));
  end component;
begin
  gen_u : for i in 0 to 2-1 generate
    u : xorfold
      generic map (W => 4, K => 3)
      port map (a => a(i*(12)+(12)-1 downto i*(12)),
                y => y(i*(4)+(4)-1 downto i*(4)));
  end generate;
end architecture;
