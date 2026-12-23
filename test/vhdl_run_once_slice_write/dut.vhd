-- A slice write of a string variable in a run-once process (#2383) lowered
-- from its initial value: the slice target resolved to the variable's
-- CONSTANT in-flight value instead of its wire, and the write was lost
-- (clifton-labs slice-lvalue, GhdlVests tc2081).
entity vhdl_run_once_slice_write is
  port (check_1, check_2, check_3 : out boolean);
end entity;
architecture test of vhdl_run_once_slice_write is
begin
  process (all)
    variable s : string(1 to 6);
    variable t : string(1 to 10) := "..........";
    variable a : string(1 to 10) := "0123456789";
  begin
    s(1 to 3) := "foo";
    s(4 to 6) := "bar";
    check_1 <= s = "foobar";
    t(2 to 8) := a(1 to 3) & "defg";
    check_2 <= t(2 to 8) = "012defg";
    check_3 <= t(1) = '.' and t(9 to 10) = "..";
  end process;
end architecture;
