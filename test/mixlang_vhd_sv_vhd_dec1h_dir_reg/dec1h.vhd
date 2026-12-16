library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity dec1h is
  generic (B : integer := 3);
  port (sel : in natural range 0 to 2**B-1;
        en : in boolean;
        y : out std_logic_vector(2**B-1 downto 0));
end entity;
architecture rtl of dec1h is
begin
  process (sel, en) begin
    y <= (others => '0');
    if en then
      y(sel) <= '1';
    end if;
  end process;
end architecture;
