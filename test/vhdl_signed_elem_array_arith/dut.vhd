-- An element of an array of a SIGNED subtype is a SIGNED value (#2544):
-- in a product, a quotient, a comparison, abs and shift_right, for an
-- element of a signal, a generic, a constant and a variable, and for an
-- element whose type is signed(7 downto 0) written in the array itself.
library ieee;
use ieee.numeric_std.all;
package vhdl_signed_elem_array_arith_pkg is
  subtype d_t is signed(7 downto 0);
  type dv is array (natural range <>) of d_t;
  type sv is array (natural range <>) of signed(7 downto 0);
end package;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vhdl_signed_elem_array_arith_pkg.all;
entity vhdl_signed_elem_array_arith is
  generic (p : dv(0 to 1) := (to_signed(-3, 8), to_signed(1, 8)));
  port (ai : in signed(15 downto 0);
        bi : in signed(15 downto 0);
        ix : in unsigned(0 downto 0);
        m1, m2, m3, m4, m5, m6, m7, m8, m9 : out signed(15 downto 0);
        d1, a1, h1, v1 : out signed(15 downto 0);
        c : out std_logic_vector(5 downto 0));
end entity;

architecture rtl of vhdl_signed_elem_array_arith is
  constant k : dv(0 to 1) := (to_signed(-5, 8), to_signed(1, 8));
  signal a : dv(0 to 1);
  signal b : sv(0 to 1);
  function bit_of(x : boolean) return std_logic is
  begin
    if x then return '1'; else return '0'; end if;
  end function;
begin
  a <= (ai(15 downto 8), ai(7 downto 0));
  b <= (bi(15 downto 8), bi(7 downto 0));
  m1 <= resize(a(1) * k(1), 16);
  m2 <= resize(a(1) * p(1), 16);
  m3 <= resize(a(1) * to_signed(1, 8), 16);
  m4 <= a(0) * a(1);
  m5 <= b(0) * b(1);
  m6 <= k(0) * p(1);
  m7 <= k(0) * a(1);
  m8 <= resize(b(1) * k(1), 16);
  m9 <= a(to_integer(ix)) * k(1);
  d1 <= resize(a(1) / to_signed(2, 8), 16);
  a1 <= resize(abs(a(1)), 16);
  h1 <= resize(shift_right(a(1), 1), 16);
  c(0) <= bit_of(a(1) < k(1));
  c(1) <= bit_of(a(1) < 0);
  c(2) <= bit_of(a(1) > p(1));
  c(3) <= bit_of(b(1) < 0);
  c(4) <= bit_of(a(0) >= a(1));
  c(5) <= bit_of(a(to_integer(ix)) < 0);
  process (a)
    variable v : dv(0 to 1);
  begin
    v := a;
    v1 <= resize(v(1) * k(1), 16);
  end process;
end architecture;
