library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_maj3_reg is
  port (clk : in std_logic;
        rst : in std_logic;
        a : in std_logic_vector(3 downto 0);
        b : in std_logic_vector(3 downto 0);
        c : in std_logic_vector(3 downto 0);
        y : out std_logic_vector(3 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_maj3_reg is
  component maj3 is
    generic (W : integer := 4);
    port (a : in std_logic_vector(W-1 downto 0);
          b : in std_logic_vector(W-1 downto 0);
          c : in std_logic_vector(W-1 downto 0);
          y : out std_logic_vector(W-1 downto 0));
  end component;
  signal c_y : std_logic_vector(3 downto 0);
begin
  u0 : maj3
    generic map (W => 4)
    port map (a => a,
              b => b,
              c => c,
              y => c_y);
  process (clk, rst) begin
    if rst = '1' then
      y <= (others => '0');
    elsif rising_edge(clk) then
      y <= c_y;
    end if;
  end process;
end architecture;
