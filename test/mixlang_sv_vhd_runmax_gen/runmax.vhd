library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity runmax is
  generic (W : integer := 6;
           SGN : boolean := false);
  port (clk : in std_logic;
        rst : in std_logic;
        clr : in std_logic;
        d : in std_logic_vector(W-1 downto 0);
        m : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of runmax is
  signal r : std_logic_vector(W-1 downto 0);
  signal bigger : boolean;
begin
  bigger <= signed(d) > signed(r) when SGN else unsigned(d) > unsigned(r);
  process (clk, rst) begin
    if rst = '1' then
      r <= (others => '0');
    elsif rising_edge(clk) then
      if clr = '1' or bigger then r <= d; end if;
    end if;
  end process;
  m <= r;
end architecture;
