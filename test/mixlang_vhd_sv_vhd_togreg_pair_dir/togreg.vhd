library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity togreg is
  generic (W : integer := 5);
  port (clk : in std_logic;
        rst : in std_logic;
        t : in std_logic_vector(W-1 downto 0);
        q : out std_logic_vector(W-1 downto 0);
        par : out std_logic);
end entity;
architecture rtl of togreg is
  signal r : std_logic_vector(W-1 downto 0);
begin
  process (clk) begin
    if rising_edge(clk) then
      if rst = '1' then r <= (others => '0'); else r <= r xor t; end if;
    end if;
  end process;
  q   <= r;
  par <= xor r;
end architecture;
