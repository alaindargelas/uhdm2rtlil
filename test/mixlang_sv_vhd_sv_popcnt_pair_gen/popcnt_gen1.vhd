library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity popcnt_gen1 is
  generic (W : integer := 8;
           CW : integer := 4);
  port (a : in std_logic_vector(2*(W)-1 downto 0);
        c : out unsigned(2*(CW)-1 downto 0));
end entity;
architecture rtl of popcnt_gen1 is
  component popcnt is
    generic (W : integer := 8;
             CW : integer := 4);
    port (a : in std_logic_vector(W-1 downto 0);
          c : out unsigned(CW-1 downto 0));
  end component;
begin
  gen_u : for i in 0 to 2-1 generate
    u : popcnt
      generic map (W => W, CW => CW)
      port map (a => a(i*(W)+(W)-1 downto i*(W)),
                c => c(i*(CW)+(CW)-1 downto i*(CW)));
  end generate;
end architecture;
