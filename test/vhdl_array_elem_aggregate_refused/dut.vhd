-- A positional aggregate whose elements are arrays (VHDL-2008, LRM
-- 9.3.3.3), mixed with scalar elements, assigned to an integer_vector:
-- `x := (y, 9, 8)` is (5, s, 9, 8) in nvc.  read_uhdm lays it out wrong
-- (#2441, NvcRegress agg7 check_5), so it refuses it.  `(y, z)`, array
-- elements only, reads right and is not refused.
entity vhdl_array_elem_aggregate_refused is
  port (s : in integer; c5 : out boolean);
end entity;
architecture test of vhdl_array_elem_aggregate_refused is
begin
  process (all) is
    variable x : integer_vector(1 to 4);
    variable y : integer_vector(1 to 2);
  begin
    y := (5, s);
    x := (y, 9, 8);
    c5 <= x = (5, s, 9, 8);
  end process;
end architecture;
