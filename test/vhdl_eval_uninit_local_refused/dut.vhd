-- A VHDL local read before it is assigned holds its type's implicit value
-- (LRM 6.4.2.3): 'U' for an `unsigned`.  The evaluator started every local
-- at 0, so `u < 3` folded TRUE and f(0) = 1, where nvc 1.23.1 gives FALSE
-- (numeric_std: metavalue detected) and f(0) = 0.  The local now starts at
-- X, which the fold does not order, and it is refused (#2420, #2431).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_eval_uninit_local_refused is
  port (o : out integer);
end;

architecture rtl of vhdl_eval_uninit_local_refused is
  function f (n : natural) return natural is
    variable u : unsigned(3 downto 0);
    variable k : natural := 0;
  begin
    if n > 0 then
      u := to_unsigned(n, 4);
    end if;
    if u < 3 then
      k := 1;
    end if;
    return k;
  end function;
  constant c : natural := f(0);
begin
  o <= c;
end;
