library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity modcnt_dir2 is
  generic (W : integer := 4;
           M : integer := 10);
  port (clk : in std_logic;
        rst_n : in std_logic;
        en : in std_logic;
        q : out unsigned(W-1 downto 0);
        wrap : out std_logic);
end entity;
architecture rtl of modcnt_dir2 is
  component modcnt is
    generic (W : integer := 4;
             M : integer := 10);
    port (clk : in std_logic;
          rst_n : in std_logic;
          en : in std_logic;
          q : out unsigned(W-1 downto 0);
          wrap : out std_logic);
  end component;
begin
  u0 : modcnt
    generic map (W => W, M => M)
    port map (clk => clk,
              rst_n => rst_n,
              en => en,
              q => q,
              wrap => wrap);
end architecture;
