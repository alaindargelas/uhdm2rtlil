library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity cmpmax_dir2 is
  generic (W : integer := 8;
           SGN : boolean := false);
  port (a : in std_logic_vector(W-1 downto 0);
        b : in std_logic_vector(W-1 downto 0);
        gt : out std_logic;
        mx : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of cmpmax_dir2 is
  component cmpmax is
    generic (W : integer := 8;
             SGN : boolean := false);
    port (a : in std_logic_vector(W-1 downto 0);
          b : in std_logic_vector(W-1 downto 0);
          gt : out std_logic;
          mx : out std_logic_vector(W-1 downto 0));
  end component;
begin
  u0 : cmpmax
    generic map (W => W, SGN => not SGN)
    port map (a => a,
              b => b,
              gt => gt,
              mx => mx);
end architecture;
