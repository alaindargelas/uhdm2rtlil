-- Writes with a non-static index BELOW a static prefix: a bit of an element
-- of an array of vectors (`p(0)(i) <= d`, NvcUnit eopt/arrayref1) and a
-- field of an element of a 2-D array of records (`g(col, row).ai <= ...`,
-- NvcUnit eopt/issue250), as concurrent assignments.  Each is the process of
-- IEEE 1076-2019 11.6, which drives the longest static prefix: the addressed
-- bits take the value and every other bit holds.  Both were refused.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_cont_dyn_elem_tail_write is
  port (i, row, col : in  integer range 0 to 1;
        d           : in  std_logic;
        dv          : in  std_logic_vector(0 to 1);
        o0, op      : out std_logic_vector(1 downto 0);
        og00, og01, og10, og11 : out std_logic_vector(0 to 1));
end;
architecture rtl of vhdl_cont_dyn_elem_tail_write is
  type slv2d is array (integer range <>) of std_logic_vector(1 downto 0);
  type cell_t is record ai : std_logic_vector(0 to 1); ao : std_logic; end record;
  type grid_t is array (integer range <>, integer range <>) of cell_t;
  signal p : slv2d(0 to 1);
  signal g : grid_t(0 to 1, 0 to 1);
begin
  p(0)(i) <= d;
  p(1) <= "00";
  g(col, row).ai <= dv when (col > 0 or row > 0) else "01";
  o0 <= p(0); op <= p(1);
  og00 <= g(0, 0).ai; og01 <= g(0, 1).ai; og10 <= g(1, 0).ai; og11 <= g(1, 1).ai;
end;
