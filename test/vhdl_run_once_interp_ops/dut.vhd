-- A `process (all)` that reads no signal runs once, at time 0, through the
-- reader's integer interpreter (#2247).  It returned 0 for every operator
-- it did not model, with only a warning (#2383): `not b`, `-i`, `abs m`
-- and `m mod 3` all read 0.  A variable with no initial value starts at
-- T'left (`integer range 3 to 9` is 3), not 0.  A value the interpreter
-- cannot compute (an array aggregate) is refused only if it reaches a
-- signal or a condition: `dead` is never read, and its 'length folds.
entity vhdl_run_once_interp_ops is
  port (a : in bit_vector(5 downto 0);
        y : out bit_vector(5 downto 0));
end entity;
architecture rtl of vhdl_run_once_interp_ops is
  signal c1, c2, c3, c4, c5, c6 : boolean;
begin
  p: process (all) is
    type arr is array (0 to 3) of integer;
    variable b    : boolean := false;
    variable i    : integer range -20 to 20 := 7;
    variable k    : integer range 3 to 9;
    variable m, n : integer range -20 to 20;
    variable dead : arr := (1, 2, 3, 4);
  begin
    m := -i;
    n := abs m;
    c1 <= not b;
    c2 <= m = -7;
    c3 <= n = 7;
    c4 <= m mod 3 = 2;
    c5 <= k = 3;
    c6 <= dead'length = 4;
  end process;
  y(0) <= a(0) when c1 else not a(0);
  y(1) <= a(1) when c2 else not a(1);
  y(2) <= a(2) when c3 else not a(2);
  y(3) <= a(3) when c4 else not a(3);
  y(4) <= a(4) when c5 else not a(4);
  y(5) <= a(5) when c6 else not a(5);
end architecture;
