library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity cmpmax_pair1 is
  generic (W : integer := 8;
           SGN : boolean := false);
  port (a_0 : in std_logic_vector(W-1 downto 0);
        b_0 : in std_logic_vector(W-1 downto 0);
        gt_0 : out std_logic;
        mx_0 : out std_logic_vector(W-1 downto 0);
        a_1 : in std_logic_vector((W+2)-1 downto 0);
        b_1 : in std_logic_vector((W+2)-1 downto 0);
        gt_1 : out std_logic;
        mx_1 : out std_logic_vector((W+2)-1 downto 0));
end entity;
architecture rtl of cmpmax_pair1 is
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
    generic map (W => W, SGN => SGN)
    port map (a => a_0,
              b => b_0,
              gt => gt_0,
              mx => mx_0);
  u1 : cmpmax
    generic map (W => W+2, SGN => SGN)
    port map (a => a_1,
              b => b_1,
              gt => gt_1,
              mx => mx_1);
end architecture;
