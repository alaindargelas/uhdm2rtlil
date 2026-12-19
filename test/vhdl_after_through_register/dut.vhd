-- A delayed assignment in a loop through a REGISTER is an accumulator, not
-- an oscillator (#2249): `after` is ignored, as synthesis does, and the
-- design reads.  The passing twin of vhdl_oscillator_through_process.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_after_through_register is
  port ( clk, rst : in std_logic;
         d : in unsigned(3 downto 0);
         q : out unsigned(3 downto 0) );
end entity;
architecture rtl of vhdl_after_through_register is
  signal c, n : unsigned(3 downto 0);
begin
  n <= c + d after 1 ns;
  process (clk) begin
    if rising_edge(clk) then
      if rst = '1' then c <= (others => '0'); else c <= n; end if;
    end if;
  end process;
  q <= c;
end architecture;
