library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_runmax_pair is
  port (clk : in std_logic;
        rst : in std_logic;
        clr_0 : in std_logic;
        d_0 : in std_logic_vector(5 downto 0);
        m_0 : out std_logic_vector(5 downto 0);
        clr_1 : in std_logic;
        d_1 : in std_logic_vector(4 downto 0);
        m_1 : out std_logic_vector(4 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_runmax_pair is
  component runmax is
    generic (W : integer := 6;
             SGN : boolean := false);
    port (clk : in std_logic;
          rst : in std_logic;
          clr : in std_logic;
          d : in std_logic_vector(W-1 downto 0);
          m : out std_logic_vector(W-1 downto 0));
  end component;
begin
  u0 : runmax
    generic map (W => 6, SGN => false)
    port map (clk => clk,
              rst => rst,
              clr => clr_0,
              d => d_0,
              m => m_0);
  u1 : runmax
    generic map (W => 5, SGN => true)
    port map (clk => clk,
              rst => rst,
              clr => clr_1,
              d => d_1,
              m => m_1);
end architecture;
