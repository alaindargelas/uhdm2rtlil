library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_sv_cmpmax_gen_dir_dir is
  port (a : in std_logic_vector(7 downto 0);
        b : in std_logic_vector(7 downto 0);
        gt : out std_logic_vector(1 downto 0);
        mx : out std_logic_vector(7 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_sv_cmpmax_gen_dir_dir is
  component cmpmax_dir1 is
    generic (W : integer := 8;
             SGN : boolean := false);
    port (a : in std_logic_vector(W-1 downto 0);
          b : in std_logic_vector(W-1 downto 0);
          gt : out std_logic;
          mx : out std_logic_vector(W-1 downto 0));
  end component;
begin
  gen_u : for i in 0 to 2-1 generate
    u : cmpmax_dir1
      generic map (W => 4, SGN => ((i) mod 2 = 1))
      port map (a => a(i*(4)+(4)-1 downto i*(4)),
                b => b(i*(4)+(4)-1 downto i*(4)),
                gt => gt(i),
                mx => mx(i*(4)+(4)-1 downto i*(4)));
  end generate;
end architecture;
