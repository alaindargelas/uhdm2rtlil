library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity bshift_reg1 is
  generic (SB : integer := 3;
           ROT : boolean := false);
  port (clk : in std_logic;
        rst_n : in std_logic;
        d : in std_logic_vector(2**SB-1 downto 0);
        amt : in unsigned(SB-1 downto 0);
        left : in std_logic;
        q : out std_logic_vector(2**SB-1 downto 0));
end entity;
architecture rtl of bshift_reg1 is
  component bshift is
    generic (SB : integer := 3;
             ROT : boolean := false);
    port (d : in std_logic_vector(2**SB-1 downto 0);
          amt : in unsigned(SB-1 downto 0);
          left : in std_logic;
          q : out std_logic_vector(2**SB-1 downto 0));
  end component;
  signal c_q : std_logic_vector(2**SB-1 downto 0);
begin
  u0 : bshift
    generic map (SB => SB, ROT => not ROT)
    port map (d => d,
              amt => amt,
              left => left,
              q => c_q);
  process (clk) begin
    if rising_edge(clk) then
      if rst_n = '0' then
        q <= (others => '0');
      else
        q <= c_q;
      end if;
    end if;
  end process;
end architecture;
