-- A process (all) that reads no signal runs once (#2383).  When the
-- interpreter cannot compute it, it is lowered as a combinational process
-- from its variables' initial values: an array variable written element by
-- element (`k(5) := 'Z'`, GhdlVests tc318) was looked up as a signal of the
-- process before its wire existed, and an array of plain INTEGER with no
-- initial value had no start value (INTEGER'left, tc381), nor had a
-- CHARACTER (NUL, tc2457).
entity vhdl_run_once_var_elem_writes is
  port (check_1, check_2, check_3, check_4 : out boolean);
end entity;
architecture test of vhdl_run_once_var_elem_writes is
  type MVL is ('0', '1', 'Z');
  type MVL_vector is array (0 to 63) of MVL;
  type int_by_bit is array (bit range '0' to '1') of integer;
begin
  process (all)
    variable k : MVL_vector;
    variable n : int_by_bit;
    variable m : integer;
    variable ch : character;
    variable cs : string(1 to 3);
  begin
    k(5) := 'Z';
    check_1 <= k(5) = 'Z' and k(4) = '0';
    n('0') := 1;
    n('1') := 0;
    check_2 <= n('0') = 1 and n('1') = 0;
    check_3 <= m = integer'low;
    cs(2) := 'x';
    check_4 <= ch = nul and cs(1) = nul and cs(2) = 'x';
  end process;
end architecture;
