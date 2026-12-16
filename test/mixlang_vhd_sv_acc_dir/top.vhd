library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_acc_dir is
  port (clk : in std_logic;
        rst_n : in std_logic;
        en : in std_logic;
        d : in signed(4 downto 0);
        q : out signed(6 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_acc_dir is
  component acc is
    generic (W : integer := 6);
    port (clk : in std_logic;
          rst_n : in std_logic;
          en : in std_logic;
          d : in signed(W-1 downto 0);
          q : out signed(W+2-1 downto 0));
  end component;
begin
  u0 : acc
    generic map (W => 5)
    port map (clk => clk,
              rst_n => rst_n,
              en => en,
              d => d,
              q => q);
end architecture;
