library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity bshift_dir2 is
  generic (SB : integer := 3;
           ROT : boolean := false);
  port (d : in std_logic_vector(2**SB-1 downto 0);
        amt : in unsigned(SB-1 downto 0);
        left : in std_logic;
        q : out std_logic_vector(2**SB-1 downto 0));
end entity;
architecture rtl of bshift_dir2 is
  component bshift is
    generic (SB : integer := 3;
             ROT : boolean := false);
    port (d : in std_logic_vector(2**SB-1 downto 0);
          amt : in unsigned(SB-1 downto 0);
          left : in std_logic;
          q : out std_logic_vector(2**SB-1 downto 0));
  end component;
begin
  u0 : bshift
    generic map (SB => SB, ROT => ROT)
    port map (d => d,
              amt => amt,
              left => left,
              q => q);
end architecture;
