-- A slice with VARIABLE bounds that are not the same expression plus a
-- constant, but stay a constant apart: ((cnt+1)*W - 1 downto cnt*W) (#2006,
-- GhdlSynth issue2043).  Written: each clock fills the next W-bit slot of
-- data.  Read: the same window of data, selected by sel.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_variable_slice_write is
  generic (N : natural := 4;
           W : natural := 4);
  port (clk  : in  std_logic;
        rst  : in  std_logic;
        inp  : in  std_logic_vector(W-1 downto 0);
        sel  : in  natural range 0 to N-1;
        data : out std_logic_vector(N*W-1 downto 0);
        slot : out std_logic_vector(W-1 downto 0));
end entity;

architecture rtl of vhdl_variable_slice_write is
  signal d : std_logic_vector(N*W-1 downto 0) := (others => '0');
begin
  process (rst, clk)
    variable cnt : natural range 0 to N-1;
  begin
    if rst = '1' then
      cnt := 0;
    elsif rising_edge(clk) then
      d((cnt+1)*W - 1 downto cnt*W) <= inp;
      if cnt < N-1 then
        cnt := cnt + 1;
      else
        cnt := 0;
      end if;
    end if;
  end process;
  data <= d;
  slot <= d((sel+1)*W - 1 downto sel*W);
end architecture;
