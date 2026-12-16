library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_clampsgn_reg_dir is
  port (clk : in std_logic;
        rst : in std_logic;
        x : in signed(5 downto 0);
        y : out signed(5 downto 0);
        hit : out std_logic);
end entity;
architecture rtl of mixlang_vhd_sv_vhd_clampsgn_reg_dir is
  component clampsgn_dir1 is
    generic (W : integer := 8;
             LIM : integer := 20);
    port (x : in signed(W-1 downto 0);
          y : out signed(W-1 downto 0);
          hit : out std_logic);
  end component;
  signal c_y : signed(5 downto 0);
  signal c_hit : std_logic;
begin
  u0 : clampsgn_dir1
    generic map (W => 6, LIM => 20)
    port map (x => x,
              y => c_y,
              hit => c_hit);
  process (clk) begin
    if rising_edge(clk) then
      if rst = '1' then
        y <= (others => '0');
        hit <= '0';
      else
        y <= c_y;
        hit <= c_hit;
      end if;
    end if;
  end process;
end architecture;
