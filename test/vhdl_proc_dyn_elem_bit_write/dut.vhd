-- A process write to a bit of an array element with a non-static bit index
-- (`r(2)(i) <= d`, #2613): the addressed bit follows d, the other bit holds.
-- The element was staged through a READ of the select, so the write went to
-- an anonymous temp and the element stayed constant 0.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_proc_dyn_elem_bit_write is
  port (i : in  integer range 0 to 1;
        d : in  std_logic;
        o : out std_logic_vector(1 downto 0));
end;
architecture rtl of vhdl_proc_dyn_elem_bit_write is
  type slv2d is array (0 to 2) of std_logic_vector(1 downto 0);
  signal r : slv2d;
begin
  process (all) begin r(2)(i) <= d; end process;
  o <= r(2);
end;
