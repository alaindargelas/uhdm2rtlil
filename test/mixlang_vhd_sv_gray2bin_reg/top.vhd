library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_gray2bin_reg is
  port (clk : in std_logic;
        rst_n : in std_logic;
        g : in std_logic_vector(8 downto 0);
        b : out std_logic_vector(8 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_gray2bin_reg is
  component gray2bin is
    generic (W : integer := 6);
    port (g : in std_logic_vector(W-1 downto 0);
          b : out std_logic_vector(W-1 downto 0));
  end component;
  signal c_b : std_logic_vector(8 downto 0);
begin
  u0 : gray2bin
    generic map (W => 9)
    port map (g => g,
              b => c_b);
  process (clk, rst_n) begin
    if rst_n = '0' then
      b <= (others => '0');
    elsif rising_edge(clk) then
      b <= c_b;
    end if;
  end process;
end architecture;
