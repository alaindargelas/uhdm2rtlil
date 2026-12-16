library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mskeq_gen2 is
  generic (W : integer := 6);
  port (a : in std_logic_vector(2*(W)-1 downto 0);
        b : in std_logic_vector(2*(W)-1 downto 0);
        m : in std_logic_vector(2*(W)-1 downto 0);
        eq : out std_logic_vector(1 downto 0);
        diff : out std_logic_vector(2*(W)-1 downto 0));
end entity;
architecture rtl of mskeq_gen2 is
  component mskeq is
    generic (W : integer := 6);
    port (a : in std_logic_vector(W-1 downto 0);
          b : in std_logic_vector(W-1 downto 0);
          m : in std_logic_vector(W-1 downto 0);
          eq : out boolean;
          diff : out std_logic_vector(W-1 downto 0));
  end component;
begin
  gen_u : for i in 0 to 2-1 generate
    signal u_eq : boolean;
  begin
    eq(i) <= '1' when u_eq else '0';
    u : mskeq
      generic map (W => W)
      port map (a => a(i*(W)+(W)-1 downto i*(W)),
                b => b(i*(W)+(W)-1 downto i*(W)),
                m => m(i*(W)+(W)-1 downto i*(W)),
                eq => u_eq,
                diff => diff(i*(W)+(W)-1 downto i*(W)));
  end generate;
end architecture;
