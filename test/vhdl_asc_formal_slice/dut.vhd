-- A slice of a function formal of an ASCENDING subtype indexes the formal's
-- own range: with `x : asc_t` (0 to 15), x(0 to 3) is the actual's LEFTMOST
-- four elements, whatever the actual's direction (LRM 9.2.5, 10.6.2.1).
-- read_uhdm took the slice bounds as bit offsets, x(0 to 3) = the actual's
-- RIGHTMOST bits, so f(x"1234") gave x"4123" (#2551).  A single element,
-- x(0), was already right.
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_asc_formal_slice is
  port (i : in std_logic_vector(15 downto 0);
        y_port, y_const, y_direct, y_asc_actual, y_whole, y_mid, y_local, y_local_const : out std_logic_vector(15 downto 0);
        y_bit : out std_logic);
end entity;
architecture rtl of vhdl_asc_formal_slice is
  subtype asc_t is std_logic_vector(0 to 15);
  subtype asc8_t is std_logic_vector(8 to 23);
  function f(x : asc_t) return std_logic_vector is
    variable r : std_logic_vector(15 downto 0);
  begin
    r(15 downto 12) := x(0 to 3);
    r(11 downto 0) := x(4 to 15);
    return r;
  end function;
  -- the formal's type written in the declaration
  function g(x : std_logic_vector(0 to 15)) return std_logic_vector is
    variable r : std_logic_vector(15 downto 0);
  begin
    r(15 downto 8) := x(8 to 15);
    r(7 downto 0) := x(0 to 7);
    return r;
  end function;
  -- an ascending range that does not start at 0
  function m(x : asc8_t) return std_logic_vector is
    variable r : std_logic_vector(15 downto 0);
  begin
    r(15 downto 14) := x(8 to 9);
    r(13 downto 0) := x(10 to 23);
    return r;
  end function;
  -- a slice of an ascending LOCAL, folded and inlined
  function p(x : std_logic_vector(15 downto 0)) return std_logic_vector is
    variable v : asc_t;
    variable r : std_logic_vector(15 downto 0);
  begin
    v := x;
    r(15 downto 12) := v(0 to 3);
    r(11 downto 0) := v(4 to 15);
    return r;
  end function;
  function h(x : asc_t) return std_logic is
  begin
    return x(0);
  end function;
  function k(x : asc_t) return std_logic_vector is
  begin
    return x;
  end function;
  signal a : asc_t;
begin
  a <= i;
  y_port       <= f(i);
  y_const      <= f(x"1234");
  y_direct     <= g(i);
  y_asc_actual <= f(a);
  y_whole      <= k(i);
  y_mid        <= m(i);
  y_bit        <= h(i);
  y_local      <= p(i);
  y_local_const <= p(x"1234");
end architecture;
