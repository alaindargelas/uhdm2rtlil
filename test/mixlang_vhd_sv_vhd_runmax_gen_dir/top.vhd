library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_runmax_gen_dir is
  port (clk : in std_logic;
        rst : in std_logic;
        clr : in std_logic_vector(1 downto 0);
        d : in std_logic_vector(7 downto 0);
        m : out std_logic_vector(7 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_runmax_gen_dir is
  component runmax_dir1 is
    generic (W : integer := 6;
             SGN : boolean := false);
    port (clk : in std_logic;
          rst : in std_logic;
          clr : in std_logic;
          d : in std_logic_vector(W-1 downto 0);
          m : out std_logic_vector(W-1 downto 0));
  end component;
begin
  gen_u : for i in 0 to 2-1 generate
    u : runmax_dir1
      generic map (W => 4, SGN => ((i) mod 2 = 1))
      port map (clk => clk,
                rst => rst,
                clr => clr(i),
                d => d(i*(4)+(4)-1 downto i*(4)),
                m => m(i*(4)+(4)-1 downto i*(4)));
  end generate;
end architecture;
