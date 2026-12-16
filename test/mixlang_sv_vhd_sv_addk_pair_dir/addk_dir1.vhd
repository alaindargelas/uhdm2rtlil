library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity addk_dir1 is
  generic (W : integer := 6;
           K : integer := -3);
  port (a : in unsigned(W-1 downto 0);
        y : out unsigned(W-1 downto 0);
        eqk : out boolean);
end entity;
architecture rtl of addk_dir1 is
  component addk is
    generic (W : integer := 6;
             K : integer := -3);
    port (a : in unsigned(W-1 downto 0);
          y : out unsigned(W-1 downto 0);
          eqk : out boolean);
  end component;
begin
  u0 : addk
    generic map (W => W, K => K-1)
    port map (a => a,
              y => y,
              eqk => eqk);
end architecture;
