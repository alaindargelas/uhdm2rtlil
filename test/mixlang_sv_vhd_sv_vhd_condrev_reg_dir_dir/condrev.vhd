library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity condrev is
  generic (W : integer := 6);
  port (d : in std_logic_vector(W-1 downto 0);
        en : in boolean;
        q : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of condrev is
  signal r : std_logic_vector(W-1 downto 0);
begin
  g : for k in 0 to W-1 generate
    r(k) <= d(W-1-k);
  end generate;
  q <= r when en else d;
end architecture;
