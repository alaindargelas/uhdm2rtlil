library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity edgedet is
  generic (W : integer := 4;
           RISE : boolean := true);
  port (clk : in std_logic;
        rst : in std_logic;
        x : in std_logic_vector(W-1 downto 0);
        p : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of edgedet is
  signal prev : std_logic_vector(W-1 downto 0);
begin
  process (clk, rst) begin
    if rst = '1' then
      prev <= (others => '0');
    elsif rising_edge(clk) then
      prev <= x;
    end if;
  end process;
  p <= x and not prev when RISE else prev and not x;
end architecture;
