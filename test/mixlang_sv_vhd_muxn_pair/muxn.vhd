library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity muxn is
  generic (W : integer := 4;
           B : integer := 2);
  port (d : in std_logic_vector(W*2**B-1 downto 0);
        s : in unsigned(B-1 downto 0);
        y : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of muxn is
begin
  process (d, s) begin
    y <= d(W-1 downto 0);
    for k in 0 to 2**B-1 loop
      if to_integer(s) = k then
        y <= d(k*W + W-1 downto k*W);
      end if;
    end loop;
  end process;
end architecture;
