-- A function argument that is a SLICE of an array ELEMENT,
-- `f(w2(0)(3 downto 0))`, binds the slice: its bits, bounds and direction
-- (#2517).  `x'length` of the formal read the array's 2 elements, so the
-- result kept 2 bits, `{2'h0, din[1:0]}`.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_func_elem_slice_arg is
  port (din : in  std_logic_vector(3 downto 0);
        sel : in  std_logic;
        c0, c3, ca, cp : out std_logic_vector(3 downto 0);
        c1  : out std_logic_vector(1 downto 0);
        yl, yr, yla, yra, yn : out integer range 0 to 15);
end entity;
architecture rtl of vhdl_func_elem_slice_arg is
  subtype e_t is std_logic_vector(4 downto 0);
  type a_t is array (0 to 1) of e_t;
  type b_t is array (0 to 1) of std_logic_vector(0 to 5);
  signal w2 : a_t;
  signal wa : b_t;
  signal v5 : std_logic_vector(4 downto 0);
  function f(x : std_logic_vector) return unsigned is
    variable r : unsigned(x'length - 1 downto 0);
  begin
    r := unsigned(x);
    return r;
  end function;
  function lft(x : std_logic_vector) return integer is
  begin
    return x'left;
  end function;
  function rgt(x : std_logic_vector) return integer is
  begin
    return x'right;
  end function;
  function len(x : std_logic_vector) return integer is
  begin
    return x'length;
  end function;
begin
  w2(0) <= '1' & din;
  w2(1) <= din & '0';
  wa(0) <= '0' & din & '1';
  wa(1) <= (others => '1');
  v5 <= '1' & din;
  c0 <= std_logic_vector(f(w2(0)(3 downto 0)));
  c1 <= std_logic_vector(f(w2(1)(2 downto 1)));
  c3 <= std_logic_vector(f(w2(to_integer(unsigned'("" & sel)))(3 downto 0)));
  ca <= std_logic_vector(f(wa(0)(1 to 4)));
  cp <= std_logic_vector(f(v5(3 downto 0)));
  yl <= lft(w2(0)(3 downto 1));
  yr <= rgt(w2(0)(3 downto 1));
  yla <= lft(wa(0)(2 to 4));
  yra <= rgt(wa(0)(2 to 4));
  yn <= len(wa(0)(1 to 4));
end architecture;
