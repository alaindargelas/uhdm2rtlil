-- A division by zero in a compile-time evaluated function (#2420): VHDL
-- stops with an error; the evaluator folded 100 / 0 to 0.  Refused.
entity vhdl_eval_div_zero_refused is
  port (o : out integer);
end;

architecture rtl of vhdl_eval_div_zero_refused is
  function f (n : natural) return integer is
  begin
    return 100 / n + 1;
  end function;
  constant c : integer := f(0);
begin
  o <= c;
end;
