library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity dec1h_gen1 is
  generic (B : integer := 3);
  port (sel : in std_logic_vector(2*(B)-1 downto 0);
        en : in std_logic_vector(1 downto 0);
        y : out std_logic_vector(2*(2**B)-1 downto 0));
end entity;
architecture rtl of dec1h_gen1 is
  component dec1h is
    generic (B : integer := 3);
    port (sel : in natural range 0 to 2**B-1;
          en : in boolean;
          y : out std_logic_vector(2**B-1 downto 0));
  end component;
begin
  gen_u : for i in 0 to 2-1 generate
    signal u_sel : natural range 0 to 2**B-1;
    signal u_en : boolean;
  begin
    u_sel <= to_integer(unsigned(sel(i*(B)+(B)-1 downto i*(B))));
    u_en <= (en(i) = '1');
    u : dec1h
      generic map (B => B)
      port map (sel => u_sel,
                en => u_en,
                y => y(i*(2**B)+(2**B)-1 downto i*(2**B)));
  end generate;
end architecture;
