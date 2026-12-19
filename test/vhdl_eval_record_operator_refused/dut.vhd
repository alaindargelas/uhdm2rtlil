-- A function folded at compile time applies a user-defined operator on a
-- RECORD ("*" on cpx).  Surelog hands it over as the predefined operator
-- with no binding to its function (Surelog #4704), so the evaluator must
-- refuse it as the inliner does: folded, it read as 0 and G was 0, not 3
-- (GhdlGna issue2572's FFT weights, a port actual folded the same way).
package p is
  type cpx is record
    re, im : integer;
  end record;
  function "*" (a, b : cpx) return cpx;
  function w(n : integer) return integer;
end package;

package body p is
  function "*" (a, b : cpx) return cpx is
  begin
    return (a.re * b.re - a.im * b.im, a.re * b.im + a.im * b.re);
  end function;
  constant J : cpx := (0, 1);
  function w(n : integer) return integer is
    variable z : cpx;
  begin
    z := J * (n, 0);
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

use work.p.all;
entity vhdl_eval_record_operator_refused is
  port (a : in integer range 0 to 7;
        y : out integer range 0 to 15);
end entity;

architecture rtl of vhdl_eval_record_operator_refused is
begin
  u3 : entity work.sub generic map (N => 3) port map (a => a, y => y);
end architecture;
