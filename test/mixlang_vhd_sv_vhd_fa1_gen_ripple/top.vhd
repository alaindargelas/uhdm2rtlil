library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_vhd_fa1_gen_ripple is
  port (a : in std_logic_vector(7 downto 0);
        b : in std_logic_vector(7 downto 0);
        ci : in std_logic_vector(1 downto 0);
        s : out std_logic_vector(7 downto 0);
        co : out std_logic_vector(1 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_vhd_fa1_gen_ripple is
  component fa1_ripple1 is
    generic (N : integer := 4);
    port (a : in std_logic_vector(N-1 downto 0);
          b : in std_logic_vector(N-1 downto 0);
          ci : in std_logic;
          s : out std_logic_vector(N-1 downto 0);
          co : out std_logic);
  end component;
begin
  gen_u : for i in 0 to 2-1 generate
    u : fa1_ripple1
      generic map (N => 4)
      port map (a => a(i*(4)+(4)-1 downto i*(4)),
                b => b(i*(4)+(4)-1 downto i*(4)),
                ci => ci(i),
                s => s(i*(4)+(4)-1 downto i*(4)),
                co => co(i));
  end generate;
end architecture;
