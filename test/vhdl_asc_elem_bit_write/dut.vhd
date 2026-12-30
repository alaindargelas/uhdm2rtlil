-- A bit or a slice written into an ASCENDING array element (#2519):
-- `ta(0)(0) <= e` on `array (0 to 1) of std_logic_vector(0 to 2)`.  Index
-- 0 is the element's LEFT bit, but the element-bit map took a range
-- starting at 0 as already 0-based and wrote the rightmost bit, so the
-- element came out reversed -- in a clocked process and a concurrent
-- assignment alike.  A plain ascending vector (tc) was right.
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_asc_elem_bit_write is
  port (clk, e : in std_logic; d : in std_logic_vector(1 downto 0);
        r0, r1, r2 : out std_logic_vector(0 to 2);
        b0 : out std_logic; s0 : out std_logic_vector(0 to 1));
end entity;
architecture rtl of vhdl_asc_elem_bit_write is
  type b_t is array (0 to 1) of std_logic_vector(0 to 2);
  signal ta, tb : b_t;
  signal tc : std_logic_vector(0 to 2);
begin
  process (clk)
  begin
    if rising_edge(clk) then
      ta(0)(0) <= e;
      ta(0)(1 to 2) <= d;
      tc(0) <= e;
      tc(1 to 2) <= d;
    end if;
  end process;
  tb(0)(0) <= e;
  tb(0)(1 to 2) <= d;
  tb(1) <= d & e;
  r0 <= ta(0);
  r1 <= tc;
  r2 <= tb(0);
  b0 <= tb(1)(2);          -- a bit read of an ascending element: e
  s0 <= tb(1)(0 to 1);     -- a slice read: d
end architecture;
