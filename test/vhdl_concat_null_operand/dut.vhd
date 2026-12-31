-- A NULL array operand of a concatenation contributes no element (LRM
-- 9.2.5): `a & z & b` with z of length 0 is `a & b`.  read_uhdm read a null
-- CONSTANT and a null function RESULT as one '0' bit, so the result was a
-- bit too wide and lost the left operand's top bit to the target, or (with
-- the null on the right) came out shifted (#2550).  A null SIGNAL already
-- read as no bit.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_concat_null_operand is
  generic (N : integer := 0);
  port (a : in unsigned(5 downto 0); b : in unsigned(21 downto 0);
        y_fn_mid, y_const_mid, y_resize_mid, y_sig_mid, y_two_null : out unsigned(27 downto 0);
        y_fn_left, y_const_left, y_const_right : out unsigned(27 downto 0);
        y_fn_right : out unsigned(6 downto 0));
end entity;
architecture rtl of vhdl_concat_null_operand is
  function rep(n : integer) return unsigned is
    variable r : unsigned(n - 1 downto 0) := (others => '0');
  begin
    return r;
  end function;
  constant z : unsigned(N - 1 downto 0) := (others => '0');
  signal s : unsigned(N - 1 downto 0);
begin
  s <= (others => '0');
  y_fn_mid      <= a & rep(N) & b;
  y_const_mid   <= a & z & b;
  y_resize_mid  <= resize(a & rep(N) & b, 28);
  y_sig_mid     <= a & s & b;
  y_two_null    <= a & z & rep(N) & b;
  y_fn_left     <= resize(rep(N) & b, 28);
  y_const_left  <= resize(z & b, 28);
  y_const_right <= resize(a & z, 28);
  y_fn_right    <= resize(a & rep(N), 7);
end architecture;
