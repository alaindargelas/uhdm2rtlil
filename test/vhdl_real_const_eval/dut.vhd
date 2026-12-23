-- Compile-time REAL arithmetic, folded exactly as IEEE doubles (#2321):
-- the INTEGER / BOOLEAN results of math_real calls, conversions and
-- comparisons, and fixed_pkg's to_sfixed / to_ufixed of a REAL constant.
-- Each value is the one nvc 1.23 computes; read as integers (the old
-- import) they were refused (#2313).
library ieee;
use ieee.math_real.all;
use ieee.fixed_pkg.all;
entity vhdl_real_const_eval is
  port (n_ceil, n_log, n_pow, n_div, n_rnd, n_neg, n_mid : out integer;
        b_lt, b_eq, b_ne : out boolean;
        f_neg : out sfixed(0 downto -18);
        f_pi  : out sfixed(3 downto -4);
        f_sat : out sfixed(3 downto -4);
        f_tie : out sfixed(3 downto -4);
        f_u   : out ufixed(3 downto -4);
        f_res : out sfixed(3 downto -4));
end;
architecture rtl of vhdl_real_const_eval is
  constant a1 : natural := 256;
  constant a2 : real := real(a1);
  constant a3 : real := log2(a2);            -- 8.0, exact
  constant a4 : real := ceil(a3);
  constant k3 : real := log2(1000.0);        -- 9.9657..., not exact
  constant P  : integer := 2;
  signal r : sfixed(3 downto -4);
begin
  n_ceil <= integer(ieee.math_real.ceil(9.9));          -- 10
  n_log  <= integer(a4) + integer(ceil(k3));            -- 8 + 10
  n_pow  <= integer(ceil(real(8) / (P ** real(1))));    -- 4
  n_div  <= integer(real(7) / 2.0);                     -- 3.5 -> 4
  n_rnd  <= integer(round(-2.5));                       -- -3
  n_neg  <= integer(-2.5);                              -- -3
  n_mid  <= integer(floor(sqrt(2.0) * 100.0));          -- 141
  b_lt   <= floor(k3) < 9.5;                            -- true
  b_eq   <= 2.0 ** 10.0 = 1024.0;                       -- true
  b_ne   <= ceil(a3) /= 8.0;                            -- false
  f_neg  <= to_sfixed(-0.000048, 0, -18);
  f_pi   <= to_sfixed(MATH_PI, 3, -4);
  f_sat  <= to_sfixed(100.0, 3, -4);
  f_tie  <= to_sfixed(-0.09375, 3, -4);
  f_u    <= to_ufixed(15.97, 3, -4);
  f_res  <= to_sfixed(real(5) / 4.0, r);
end;
