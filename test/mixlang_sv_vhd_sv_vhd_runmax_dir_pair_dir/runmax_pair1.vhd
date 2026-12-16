library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity runmax_pair1 is
  generic (W : integer := 6;
           SGN : boolean := false);
  port (clk : in std_logic;
        rst : in std_logic;
        clr_0 : in std_logic;
        d_0 : in std_logic_vector(W-1 downto 0);
        m_0 : out std_logic_vector(W-1 downto 0);
        clr_1 : in std_logic;
        d_1 : in std_logic_vector((W+1)-1 downto 0);
        m_1 : out std_logic_vector((W+1)-1 downto 0));
end entity;
architecture rtl of runmax_pair1 is
  component runmax_dir2 is
    generic (W : integer := 6;
             SGN : boolean := false);
    port (clk : in std_logic;
          rst : in std_logic;
          clr : in std_logic;
          d : in std_logic_vector(W-1 downto 0);
          m : out std_logic_vector(W-1 downto 0));
  end component;
begin
  u0 : runmax_dir2
    generic map (W => W, SGN => SGN)
    port map (clk => clk,
              rst => rst,
              clr => clr_0,
              d => d_0,
              m => m_0);
  u1 : runmax_dir2
    generic map (W => W+1, SGN => not SGN)
    port map (clk => clk,
              rst => rst,
              clr => clr_1,
              d => d_1,
              m => m_1);
end architecture;
