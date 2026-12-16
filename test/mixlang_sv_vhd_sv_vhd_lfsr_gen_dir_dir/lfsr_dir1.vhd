library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity lfsr_dir1 is
  generic (W : integer := 8;
           TAPS : integer := 184;
           SEED : integer := 1);
  port (clk : in std_logic;
        rst_n : in std_logic;
        ld : in std_logic;
        d : in std_logic_vector(W-1 downto 0);
        q : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of lfsr_dir1 is
  component lfsr_dir2 is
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
  u0 : lfsr_dir2
    generic map (W => W, TAPS => TAPS, SEED => SEED)
    port map (clk => clk,
              rst_n => rst_n,
              ld => ld,
              d => d,
              q => q);
end architecture;
