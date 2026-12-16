library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity fa1_ripple1 is
  generic (N : integer := 4);
  port (a : in std_logic_vector(N-1 downto 0);
        b : in std_logic_vector(N-1 downto 0);
        ci : in std_logic;
        s : out std_logic_vector(N-1 downto 0);
        co : out std_logic);
end entity;
architecture rtl of fa1_ripple1 is
  component fa1 is
    port (a : in std_logic;
          b : in std_logic;
          ci : in std_logic;
          s : out std_logic;
          co : out std_logic);
  end component;
  signal c : std_logic_vector(N downto 0);
begin
  c(0) <= ci;
  gen_u : for i in 0 to N-1 generate
    u : fa1
      port map (a => a(i), b => b(i), ci => c(i), s => s(i), co => c(i+1));
  end generate;
  co <= c(N);
end architecture;
