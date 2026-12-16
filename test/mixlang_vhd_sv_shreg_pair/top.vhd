library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_shreg_pair is
  port (clk : in std_logic;
        rst : in std_logic;
        en_0 : in std_logic;
        d_0 : in std_logic_vector(2 downto 0);
        q_0 : out std_logic_vector(2 downto 0);
        en_1 : in std_logic;
        d_1 : in std_logic_vector(3 downto 0);
        q_1 : out std_logic_vector(3 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_shreg_pair is
  component shreg is
    generic (W : integer := 4;
             DEPTH : integer := 3);
    port (clk : in std_logic;
          rst : in std_logic;
          en : in std_logic;
          d : in std_logic_vector(W-1 downto 0);
          q : out std_logic_vector(W-1 downto 0));
  end component;
begin
  u0 : shreg
    generic map (W => 3, DEPTH => 2)
    port map (clk => clk,
              rst => rst,
              en => en_0,
              d => d_0,
              q => q_0);
  u1 : shreg
    generic map (W => 4, DEPTH => 4)
    port map (clk => clk,
              rst => rst,
              en => en_1,
              d => d_1,
              q => q_1);
end architecture;
