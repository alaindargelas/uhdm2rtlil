library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity lfsr is
  generic (W : integer := 8;
           TAPS : integer := 184;
           SEED : integer := 1);
  port (clk : in std_logic;
        rst_n : in std_logic;
        ld : in std_logic;
        d : in std_logic_vector(W-1 downto 0);
        q : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of lfsr is
  constant MASK : std_logic_vector(W-1 downto 0) := std_logic_vector(to_unsigned(TAPS, W));
  signal r : std_logic_vector(W-1 downto 0);
begin
  process (clk) begin
    if rising_edge(clk) then
      if rst_n = '0' then
        r <= std_logic_vector(to_unsigned(SEED, W));
      elsif ld = '1' then
        r <= d;
      else
        r <= r(W-2 downto 0) & (xor (r and MASK));
      end if;
    end if;
  end process;
  q <= r;
end architecture;
