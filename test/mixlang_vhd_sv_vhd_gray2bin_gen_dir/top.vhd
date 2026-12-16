library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_gray2bin_gen_dir is
  port (g : in std_logic_vector(9 downto 0);
        b : out std_logic_vector(9 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_gray2bin_gen_dir is
  component gray2bin_dir1 is
    generic (W : integer := 6);
    port (g : in std_logic_vector(W-1 downto 0);
          b : out std_logic_vector(W-1 downto 0));
  end component;
begin
  gen_u : for i in 0 to 2-1 generate
    u : gray2bin_dir1
      generic map (W => 5)
      port map (g => g(i*(5)+(5)-1 downto i*(5)),
                b => b(i*(5)+(5)-1 downto i*(5)));
  end generate;
end architecture;
