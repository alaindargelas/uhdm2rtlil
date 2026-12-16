library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity satadd_reg1 is
  generic (W : integer := 8);
  port (clk : in std_logic;
        rst_n : in std_logic;
        a : in unsigned(W-1 downto 0);
        b : in unsigned(W-1 downto 0);
        s : out unsigned(W-1 downto 0);
        ovf : out std_logic);
end entity;
architecture rtl of satadd_reg1 is
  component satadd is
    generic (W : integer := 8);
    port (a : in unsigned(W-1 downto 0);
          b : in unsigned(W-1 downto 0);
          s : out unsigned(W-1 downto 0);
          ovf : out std_logic);
  end component;
  signal c_s : unsigned(W-1 downto 0);
  signal c_ovf : std_logic;
begin
  u0 : satadd
    generic map (W => W)
    port map (a => a,
              b => b,
              s => c_s,
              ovf => c_ovf);
  process (clk, rst_n) begin
    if rst_n = '0' then
      s <= (others => '0');
      ovf <= '0';
    elsif rising_edge(clk) then
      s <= c_s;
      ovf <= c_ovf;
    end if;
  end process;
end architecture;
