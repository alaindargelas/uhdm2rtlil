-- A function folded at compile time applies a user-defined operator on a
-- RECORD ("*" on cpx).  Surelog binds the call to its function since
-- #4704, and the aggregate actual `(n, 0)` is laid out by the formal's
-- record type: G = w(N) = N.  Unbound, the evaluator refused it; with the
-- binding and no layout, the actual was not a constant and G read 0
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
entity vhdl_eval_record_operator_fold is
  port (a : in integer range 0 to 7;
        y : out integer range 0 to 15;
        z : out integer range 0 to 15);
end entity;

architecture rtl of vhdl_eval_record_operator_fold is
begin
  u3 : entity work.sub generic map (N => 3) port map (a => a, y => y);
  u5 : entity work.sub generic map (N => 5) port map (a => a, y => z);
end architecture;
