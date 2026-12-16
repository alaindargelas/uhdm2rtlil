library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_muxn_reg_dir is
  port (clk : in std_logic;
        rst_n : in std_logic;
        d : in std_logic_vector(11 downto 0);
        s : in std_logic_vector(1 downto 0);
        y : out std_logic_vector(2 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_muxn_reg_dir is
  component muxn_dir1 is
    generic (W : integer := 4;
             B : integer := 2);
    port (d : in std_logic_vector(W*2**B-1 downto 0);
          s : in unsigned(B-1 downto 0);
          y : out std_logic_vector(W-1 downto 0));
  end component;
  signal c_y : std_logic_vector(2 downto 0);
  signal u0_s : unsigned(1 downto 0);
begin
  u0_s <= unsigned(s);
  u0 : muxn_dir1
    generic map (W => 3, B => 2)
    port map (d => d,
              s => u0_s,
              y => c_y);
  process (clk, rst_n) begin
    if rst_n = '0' then
      y <= (others => '0');
    elsif rising_edge(clk) then
      y <= c_y;
    end if;
  end process;
end architecture;
