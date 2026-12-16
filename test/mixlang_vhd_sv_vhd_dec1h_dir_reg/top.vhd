library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_dec1h_dir_reg is
  port (clk : in std_logic;
        rst : in std_logic;
        sel : in std_logic_vector(1 downto 0);
        en : in std_logic;
        y : out std_logic_vector(3 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_dec1h_dir_reg is
  component dec1h_reg1 is
    generic (B : integer := 3);
    port (clk : in std_logic;
          rst : in std_logic;
          sel : in std_logic_vector(B-1 downto 0);
          en : in boolean;
          y : out std_logic_vector(2**B-1 downto 0));
  end component;
  signal u0_en : boolean;
begin
  u0_en <= (en = '1');
  u0 : dec1h_reg1
    generic map (B => 2)
    port map (clk => clk,
              rst => rst,
              sel => sel,
              en => u0_en,
              y => y);
end architecture;
