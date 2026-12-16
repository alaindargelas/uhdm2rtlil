library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_edgedet_dir_gen is
  port (clk : in std_logic;
        rst : in std_logic;
        x : in std_logic_vector(3 downto 0);
        p : out std_logic_vector(3 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_edgedet_dir_gen is
  component edgedet_gen1 is
    generic (W : integer := 4);
    port (clk : in std_logic;
          rst : in std_logic;
          x : in std_logic_vector(2*(W)-1 downto 0);
          p : out std_logic_vector(2*(W)-1 downto 0));
  end component;
begin
  u0 : edgedet_gen1
    generic map (W => 2)
    port map (clk => clk,
              rst => rst,
              x => x,
              p => p);
end architecture;
