library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_satadd_gen is
  port (a : in unsigned(11 downto 0);
        b : in unsigned(11 downto 0);
        s : out unsigned(11 downto 0);
        ovf : out std_logic_vector(2 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_satadd_gen is
  component satadd is
    generic (W : integer := 8);
    port (a : in unsigned(W-1 downto 0);
          b : in unsigned(W-1 downto 0);
          s : out unsigned(W-1 downto 0);
          ovf : out std_logic);
  end component;
begin
  gen_u : for i in 0 to 3-1 generate
    u : satadd
      generic map (W => 4)
      port map (a => a(i*(4)+(4)-1 downto i*(4)),
                b => b(i*(4)+(4)-1 downto i*(4)),
                s => s(i*(4)+(4)-1 downto i*(4)),
                ovf => ovf(i));
  end generate;
end architecture;
