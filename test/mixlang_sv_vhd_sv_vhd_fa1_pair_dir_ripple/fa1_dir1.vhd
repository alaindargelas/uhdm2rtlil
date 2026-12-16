library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity fa1_dir1 is
  generic (N : integer := 4);
  port (a : in std_logic_vector(N-1 downto 0);
        b : in std_logic_vector(N-1 downto 0);
        ci : in std_logic;
        s : out std_logic_vector(N-1 downto 0);
        co : out std_logic);
end entity;
architecture rtl of fa1_dir1 is
  component fa1_ripple2 is
    generic (N : integer := 4);
    port (a : in std_logic_vector(N-1 downto 0);
          b : in std_logic_vector(N-1 downto 0);
          ci : in std_logic;
          s : out std_logic_vector(N-1 downto 0);
          co : out std_logic);
  end component;
begin
  u0 : fa1_ripple2
    generic map (N => N)
    port map (a => a,
              b => b,
              ci => ci,
              s => s,
              co => co);
end architecture;
