library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity acc is
  generic (W : integer := 6);
  port (clk : in std_logic;
        rst_n : in std_logic;
        en : in std_logic;
        d : in signed(W-1 downto 0);
        q : out signed(W+2-1 downto 0));
end entity;
architecture rtl of acc is
  signal r : signed(W+1 downto 0);
begin
  process (clk, rst_n) begin
    if rst_n = '0' then
      r <= (others => '0');
    elsif rising_edge(clk) then
      if en = '1' then r <= r + resize(d, W+2); end if;
    end if;
  end process;
  q <= r;
end architecture;
