-- Twin of vhdl_eval_record_operator_refused: the same compile-time fold
-- over a RECORD, with the product written out field by field instead of
-- through a user-defined "*".  Nothing here is an operator on a record,
-- so the evaluator folds it: C = w(3) = 3, D = w(5) = 5.
package p is
  type cpx is record
    re, im : integer;
  end record;
  function w(n : integer) return integer;
end package;

package body p is
  constant J : cpx := (0, 1);
  function w(n : integer) return integer is
    variable z : cpx;
  begin
    z.re := J.re * n;
    z.im := J.im * n;
    return z.im;
  end function;
end package body;

use work.p.all;
entity sub is
  generic (N : integer;
           G : integer := w(N));
  port (a : in integer range 0 to 7;
        y : out integer range 0 to 15);
end entity;

architecture rtl of sub is
begin
  y <= a + G;
end architecture;

entity vhdl_eval_record_fields_fold is
  port (a : in integer range 0 to 7;
        y : out integer range 0 to 15;
        z : out integer range 0 to 15);
end entity;

architecture rtl of vhdl_eval_record_fields_fold is
begin
  u3 : entity work.sub generic map (N => 3) port map (a => a, y => y);
  u5 : entity work.sub generic map (N => 5) port map (a => a, y => z);
end architecture;
