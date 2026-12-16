library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_lfsr_gen is
  port (clk : in std_logic;
        rst_n : in std_logic;
        ld : in std_logic_vector(1 downto 0);
        d : in std_logic_vector(11 downto 0);
        q : out std_logic_vector(11 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_lfsr_gen is
  component lfsr is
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
  gen_u : for i in 0 to 2-1 generate
    u : lfsr
      generic map (W => 6, TAPS => 33, SEED => i+5)
      port map (clk => clk,
                rst_n => rst_n,
                ld => ld(i),
                d => d(i*(6)+(6)-1 downto i*(6)),
                q => q(i*(6)+(6)-1 downto i*(6)));
  end generate;
end architecture;
