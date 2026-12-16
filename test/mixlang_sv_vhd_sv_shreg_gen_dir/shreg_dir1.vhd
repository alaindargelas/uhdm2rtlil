library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity shreg_dir1 is
  generic (W : integer := 4;
           DEPTH : integer := 3);
  port (clk : in std_logic;
        rst : in std_logic;
        en : in std_logic;
        d : in std_logic_vector(W-1 downto 0);
        q : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of shreg_dir1 is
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
    generic map (W => W, DEPTH => DEPTH+1)
    port map (clk => clk,
              rst => rst,
              en => en,
              d => d,
              q => q);
end architecture;
