library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity satadd_dir1 is
  generic (W : integer := 8);
  port (a : in unsigned((W+1)-1 downto 0);
        b : in unsigned((W+1)-1 downto 0);
        s : out unsigned((W+1)-1 downto 0);
        ovf : out std_logic);
end entity;
architecture rtl of satadd_dir1 is
  component satadd is
    generic (W : integer := 8);
    port (a : in unsigned(W-1 downto 0);
          b : in unsigned(W-1 downto 0);
          s : out unsigned(W-1 downto 0);
          ovf : out std_logic);
  end component;
begin
  u0 : satadd
    generic map (W => W+1)
    port map (a => a,
              b => b,
              s => s,
              ovf => ovf);
end architecture;
