library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_bshift_gen is
  port (d : in std_logic_vector(7 downto 0);
        amt : in std_logic_vector(3 downto 0);
        left : in std_logic_vector(1 downto 0);
        q : out std_logic_vector(7 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_bshift_gen is
  component bshift is
    generic (SB : integer := 3;
             ROT : boolean := false);
    port (d : in std_logic_vector(2**SB-1 downto 0);
          amt : in unsigned(SB-1 downto 0);
          left : in std_logic;
          q : out std_logic_vector(2**SB-1 downto 0));
  end component;
begin
  gen_u : for i in 0 to 2-1 generate
    signal u_amt : unsigned(1 downto 0);
  begin
    u_amt <= unsigned(amt(i*(2)+(2)-1 downto i*(2)));
    u : bshift
      generic map (SB => 2, ROT => ((i) mod 2 = 1))
      port map (d => d(i*(4)+(4)-1 downto i*(4)),
                amt => u_amt,
                left => left(i),
                q => q(i*(4)+(4)-1 downto i*(4)));
  end generate;
end architecture;
