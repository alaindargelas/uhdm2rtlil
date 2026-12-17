-- A procedure with TWO conditional returns (#2220): the second was not
-- taken, the statements after it still ran.  `if c then return; end if;`
-- and the VHDL-2019 `return when c;`.
entity vhdl_proc_two_cond_returns is
  port (x      : in  integer range -10 to 10;
        r1, r2 : out integer range 0 to 3);
end entity;
architecture a of vhdl_proc_two_cond_returns is
  procedure bar (x : integer; variable r : out integer) is
  begin
    r := 1;
    if x = 2 then return; end if;
    r := 2;
    if x > 0 then return; end if;
    r := 3;
  end procedure;
  procedure baz (x : integer; variable r : out integer) is
  begin
    r := 1;
    return when x = 2;
    r := 2;
    return when x > 0;
    r := 3;
  end procedure;
begin
  process (x) is
    variable r, s : integer;
  begin
    bar(x, r);
    baz(x, s);
    r1 <= r;
    r2 <= s;
  end process;
end architecture;
