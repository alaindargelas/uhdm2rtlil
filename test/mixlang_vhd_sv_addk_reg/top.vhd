library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_addk_reg is
  port (clk : in std_logic;
        rst_n : in std_logic;
        a : in std_logic_vector(5 downto 0);
        y : out std_logic_vector(5 downto 0);
        eqk : out std_logic);
end entity;
architecture rtl of mixlang_vhd_sv_addk_reg is
  component addk is
    generic (W : integer := 6;
             K : integer := -3);
    port (a : in unsigned(W-1 downto 0);
          y : out unsigned(W-1 downto 0);
          eqk : out boolean);
  end component;
  signal c_y : unsigned(5 downto 0);
  signal c_eqk : boolean;
  signal u0_a : unsigned(5 downto 0);
begin
  u0_a <= unsigned(a);
  u0 : addk
    generic map (W => 6, K => -3)
    port map (a => u0_a,
              y => c_y,
              eqk => c_eqk);
  process (clk) begin
    if rising_edge(clk) then
      if rst_n = '0' then
        y <= (others => '0');
        eqk <= '0';
      else
        y <= std_logic_vector(c_y);
        if c_eqk then eqk <= '1'; else eqk <= '0'; end if;
      end if;
    end if;
  end process;
end architecture;
