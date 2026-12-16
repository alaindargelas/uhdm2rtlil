library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity stretch is
  generic (N : integer := 3;
           CB : integer := 2);
  port (clk : in std_logic;
        rst_n : in std_logic;
        x : in std_logic;
        y : out std_logic);
end entity;
architecture rtl of stretch is
  signal cnt : unsigned(CB-1 downto 0);
begin
  process (clk) begin
    if rising_edge(clk) then
      if rst_n = '0' then
        cnt <= (others => '0');
      elsif x = '1' then
        cnt <= to_unsigned(N, CB);
      elsif cnt /= 0 then
        cnt <= cnt - 1;
      end if;
    end if;
  end process;
  y <= '1' when x = '1' or cnt /= 0 else '0';
end architecture;
