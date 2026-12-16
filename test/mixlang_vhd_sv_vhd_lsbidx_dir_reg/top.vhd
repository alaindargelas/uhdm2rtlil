library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_lsbidx_dir_reg is
  port (clk : in std_logic;
        rst : in std_logic;
        r : in std_logic_vector(7 downto 0);
        idx : out std_logic_vector(2 downto 0);
        vld : out std_logic);
end entity;
architecture rtl of mixlang_vhd_sv_vhd_lsbidx_dir_reg is
  component lsbidx_reg1 is
    generic (W : integer := 8;
             B : integer := 3);
    port (clk : in std_logic;
          rst : in std_logic;
          r : in std_logic_vector(W-1 downto 0);
          idx : out unsigned(B-1 downto 0);
          vld : out std_logic);
  end component;
  signal u0_idx : unsigned(2 downto 0);
begin
  idx <= std_logic_vector(u0_idx);
  u0 : lsbidx_reg1
    generic map (W => 8, B => 3)
    port map (clk => clk,
              rst => rst,
              r => r,
              idx => u0_idx,
              vld => vld);
end architecture;
