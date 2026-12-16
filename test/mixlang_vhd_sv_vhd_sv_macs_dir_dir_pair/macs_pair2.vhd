library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity macs_pair2 is
  generic (W : integer := 4);
  port (a_0 : in signed(W-1 downto 0);
        b_0 : in signed(W-1 downto 0);
        c_0 : in signed(2*W-1 downto 0);
        y_0 : out signed(2*W-1 downto 0);
        a_1 : in signed((W+1)-1 downto 0);
        b_1 : in signed((W+1)-1 downto 0);
        c_1 : in signed(2*(W+1)-1 downto 0);
        y_1 : out signed(2*(W+1)-1 downto 0));
end entity;
architecture rtl of macs_pair2 is
  component macs is
    generic (W : integer := 4);
    port (a : in signed(W-1 downto 0);
          b : in signed(W-1 downto 0);
          c : in signed(2*W-1 downto 0);
          y : out signed(2*W-1 downto 0));
  end component;
begin
  u0 : macs
    generic map (W => W)
    port map (a => a_0,
              b => b_0,
              c => c_0,
              y => y_0);
  u1 : macs
    generic map (W => W+1)
    port map (a => a_1,
              b => b_1,
              c => c_1,
              y => y_1);
end architecture;
