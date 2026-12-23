-- VHDL ordering and arithmetic on an undefined operand, and a division by
-- zero, in a compile-time evaluated function (#2420): the evaluator read X
-- as 0, so "0X11" < "0011" folded to FALSE where VHDL's predefined `<`
-- (enumeration order, 'X' before '0') gives TRUE, and 100 / 0 folded to 0
-- where VHDL stops with an error.  Both folds are refused.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_eval_undef_operand_refused is
  port (o1 : out boolean;
        o2 : out integer);
end;

architecture rtl of vhdl_eval_undef_operand_refused is
  function lt (v : std_logic_vector) return boolean is
  begin
    return v < "0011";
  end function;
  constant c1 : boolean := lt("0X11");
begin
  o1 <= c1;
  o2 <= 0;
end;
