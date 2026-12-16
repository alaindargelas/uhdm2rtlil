library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity edgedet_dir2 is
  generic (W : integer := 4;
           RISE : boolean := true);
  port (clk : in std_logic;
        rst : in std_logic;
        x : in std_logic_vector(W-1 downto 0);
        p : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of edgedet_dir2 is
  component edgedet is
    generic (W : integer := 4;
             RISE : boolean := true);
    port (clk : in std_logic;
          rst : in std_logic;
          x : in std_logic_vector(W-1 downto 0);
          p : out std_logic_vector(W-1 downto 0));
  end component;
begin
  u0 : edgedet
    generic map (W => W, RISE => RISE)
    port map (clk => clk,
              rst => rst,
              x => x,
              p => p);
end architecture;
