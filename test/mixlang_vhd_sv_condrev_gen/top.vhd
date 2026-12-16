library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_condrev_gen is
  port (d : in std_logic_vector(7 downto 0);
        en : in std_logic_vector(1 downto 0);
        q : out std_logic_vector(7 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_condrev_gen is
  component condrev is
    generic (W : integer := 6);
    port (d : in std_logic_vector(W-1 downto 0);
          en : in boolean;
          q : out std_logic_vector(W-1 downto 0));
  end component;
begin
  gen_u : for i in 0 to 2-1 generate
    signal u_en : boolean;
  begin
    u_en <= (en(i) = '1');
    u : condrev
      generic map (W => 4)
      port map (d => d(i*(4)+(4)-1 downto i*(4)),
                en => u_en,
                q => q(i*(4)+(4)-1 downto i*(4)));
  end generate;
end architecture;
