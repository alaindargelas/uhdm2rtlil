library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mixlang_vhd_sv_edgedet_gen is
  port (clk : in std_logic;
        rst : in std_logic;
        x : in std_logic_vector(3 downto 0);
        p : out std_logic_vector(3 downto 0));
end entity;
architecture rtl of mixlang_vhd_sv_edgedet_gen is
  component edgedet is
    generic (W : integer := 4;
             RISE : boolean := true);
    port (clk : in std_logic;
          rst : in std_logic;
          x : in std_logic_vector(W-1 downto 0);
          p : out std_logic_vector(W-1 downto 0));
  end component;
begin
  gen_u : for i in 0 to 4-1 generate
    u : edgedet
      generic map (W => 1, RISE => ((i) mod 2 = 1))
      port map (clk => clk,
                rst => rst,
                x => x(i*(1)+(1)-1 downto i*(1)),
                p => p(i*(1)+(1)-1 downto i*(1)));
  end generate;
end architecture;
