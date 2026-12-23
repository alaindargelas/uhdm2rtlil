-- `not` and `abs` in a compile-time evaluated function body (#2420).  A
-- function returning a record is folded by the evaluator alone, which had
-- no case for either operation: the constant was refused.
entity vhdl_eval_not_abs is
  port (o1, o2 : out integer;
        o3 : out bit_vector(7 downto 0));
end;
architecture rtl of vhdl_eval_not_abs is
  type t_res is record
    best : integer;
    flips : integer;
    mask : bit_vector(7 downto 0);
  end record;
  function f (n, target : natural) return t_res is
    variable r : t_res := (best => 0, flips => 0, mask => x"05");
    variable err : integer := 1000;
    variable b : boolean := false;
  begin
    for i in 0 to n loop
      if abs (i * 7 - target) < err then
        err := abs (i * 7 - target);
        r.best := i;
      end if;
      if not (i = 2) then b := not b; end if;
      if b then r.flips := r.flips + 1; end if;
    end loop;
    r.mask := not r.mask;
    return r;
  end function;
  constant c : t_res := f(9, 40);
begin
  o1 <= c.best; o2 <= c.flips; o3 <= c.mask;
end;
