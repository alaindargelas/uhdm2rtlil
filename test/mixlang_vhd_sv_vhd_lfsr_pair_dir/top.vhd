library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_lfsr_pair_dir is
  port (clk : in std_logic;
        rst_n : in std_logic;
        ld_0 : in std_logic;
        d_0 : in std_logic_vector(6 downto 0);
        q_0 : out std_logic_vector(6 downto 0);
        ld_1 : in std_logic;
        d_1 : in std_logic_vector(3 downto 0);
        q_1 : out std_logic_vector(3 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_lfsr_pair_dir is
  component lfsr_dir1 is
    generic (W : integer := 8;
             TAPS : integer := 184;
             SEED : integer := 1);
    port (clk : in std_logic;
          rst_n : in std_logic;
          ld : in std_logic;
          d : in std_logic_vector(W-1 downto 0);
          q : out std_logic_vector(W-1 downto 0));
  end component;
begin
  u0 : lfsr_dir1
    generic map (W => 7, TAPS => 65, SEED => 3)
    port map (clk => clk,
              rst_n => rst_n,
              ld => ld_0,
              d => d_0,
              q => q_0);
  u1 : lfsr_dir1
    generic map (W => 4, TAPS => 9, SEED => 15)
    port map (clk => clk,
              rst_n => rst_n,
              ld => ld_1,
              d => d_1,
              q => q_1);
end architecture;
