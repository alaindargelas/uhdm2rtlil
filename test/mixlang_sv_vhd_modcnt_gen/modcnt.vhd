library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity modcnt is
  generic (W : integer := 4;
           M : integer := 10);
  port (clk : in std_logic;
        rst_n : in std_logic;
        en : in std_logic;
        q : out unsigned(W-1 downto 0);
        wrap : out std_logic);
end entity;
architecture rtl of modcnt is
  signal r : unsigned(W-1 downto 0);
begin
  process (clk, rst_n) begin
    if rst_n = '0' then
      r <= (others => '0');
    elsif rising_edge(clk) then
      if en = '1' then
        if r = M - 1 then r <= (others => '0'); else r <= r + 1; end if;
      end if;
    end if;
  end process;
  q    <= r;
  wrap <= '1' when en = '1' and r = M - 1 else '0';
end architecture;
