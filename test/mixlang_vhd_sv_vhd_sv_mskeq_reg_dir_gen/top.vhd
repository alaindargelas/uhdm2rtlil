library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_sv_mskeq_reg_dir_gen is
  port (clk : in std_logic;
        rst : in std_logic;
        a : in std_logic_vector(5 downto 0);
        b : in std_logic_vector(5 downto 0);
        m : in std_logic_vector(5 downto 0);
        eq : out std_logic_vector(1 downto 0);
        diff : out std_logic_vector(5 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_sv_mskeq_reg_dir_gen is
  component mskeq_dir1 is
    generic (W : integer := 6);
    port (a : in std_logic_vector(2*(W)-1 downto 0);
          b : in std_logic_vector(2*(W)-1 downto 0);
          m : in std_logic_vector(2*(W)-1 downto 0);
          eq : out std_logic_vector(1 downto 0);
          diff : out std_logic_vector(2*(W)-1 downto 0));
  end component;
  signal c_eq : std_logic_vector(1 downto 0);
  signal c_diff : std_logic_vector(5 downto 0);
begin
  u0 : mskeq_dir1
    generic map (W => 3)
    port map (a => a,
              b => b,
              m => m,
              eq => c_eq,
              diff => c_diff);
  process (clk) begin
    if rising_edge(clk) then
      if rst = '1' then
        eq <= (others => '0');
        diff <= (others => '0');
      else
        eq <= c_eq;
        diff <= c_diff;
      end if;
    end if;
  end process;
end architecture;
