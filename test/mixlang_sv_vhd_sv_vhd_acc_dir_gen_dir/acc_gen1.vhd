library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity acc_gen1 is
  generic (W : integer := 6);
  port (clk : in std_logic;
        rst_n : in std_logic;
        en : in std_logic_vector(1 downto 0);
        d : in signed(2*((W+1))-1 downto 0);
        q : out signed(2*((W+1)+2)-1 downto 0));
end entity;
architecture rtl of acc_gen1 is
  component acc_dir2 is
    generic (W : integer := 6);
    port (clk : in std_logic;
          rst_n : in std_logic;
          en : in std_logic;
          d : in signed((W+1)-1 downto 0);
          q : out signed((W+1)+2-1 downto 0));
  end component;
begin
  gen_u : for i in 0 to 2-1 generate
    u : acc_dir2
      generic map (W => W)
      port map (clk => clk,
                rst_n => rst_n,
                en => en(i),
                d => d(i*((W+1))+((W+1))-1 downto i*((W+1))),
                q => q(i*((W+1)+2)+((W+1)+2)-1 downto i*((W+1)+2)));
  end generate;
end architecture;
