-- Arrays of a USER array type are laid out as unpacked arrays, their lowest
-- index at the LSB.  On an ASCENDING range that is the opposite end from a
-- bit_vector's, so every crossing between the two lays the elements out
-- again (#2409): a bit-string literal assigned to or compared with such an
-- array, a conversion to or from a vector type, a select or an aggregate
-- compare on a function returning a variable of such a type, and a slice of
-- a process variable of an enumeration-indexed subtype (GhdlVests tc1121 /
-- tc1122).  An array object's value keeps that layout wherever it is built:
-- a positional initializer of a function variable (tc1040) or of a
-- DESCENDING process variable (tc2085), and an aggregate qualified by the
-- type, named in any order or with `others` (tc2440); and `=` between two
-- such objects of opposite directions compares them from the left (tc2004).  numeric_bit's
-- `a + 1` keeps a'length bits in a comparison.
library ieee;
use ieee.numeric_bit.all;
entity vhdl_ascending_user_array_layout is
  port (a : in bit_vector(0 to 2);
        u : in unsigned(3 downto 0);
        y : out bit_vector(0 to 1);
        check_1, check_2, check_3, check_4, check_5, check_6, check_7,
        check_8, check_9, check_10, check_11, check_12, check_13, check_14 : out boolean);
end entity;
architecture rtl of vhdl_ascending_user_array_layout is
  type ENUM1 is (M1, M2, M3, M4, M5, M6);
  type A1 is array (ENUM1 range <>) of bit;
  subtype A12 is A1 (M4 to M6);
  subtype A16 is A1 (M1 to M6);
  type ubv is array (natural range <>) of bit;
  type bov is array (natural range <>) of boolean;
  signal V12 : A12;
  signal t : ubv(0 to 3);
  function f3 return bov is
    variable rv : bov(0 to 2) := (false, false, false);
  begin
    rv := (true, false, false);
    return rv;
  end function;
  type IA is array (1 to 4) of integer;
  function f4 return IA is
    variable v : IA := (1, 2, 3, 4);
  begin
    return v;
  end function;
  subtype bdn is bov (4 downto 1);
  type SEV_ARR is array (SEVERITY_LEVEL range <>) of bit;
  subtype SEV_PART is SEV_ARR (WARNING to FAILURE);
  subtype C_PART is ubv (1 to 5);
  type IX is array (positive range <>) of integer;
  subtype IX_UP is IX (1 to 3);
  subtype IX_DN is IX (3 downto 1);
  function f2 (x : unsigned(3 downto 0)) return unsigned is
    variable rv : unsigned(3 downto 0);
  begin
    rv := x + 1;
    return rv;
  end function;
begin
  V12 <= A12(a);
  y <= bit_vector(V12(M4 to M5));
  t <= "0011";
  check_1 <= y = a(0 to 1);
  check_2 <= t(0) = '0' and t(1) = '0' and t(3) = '1';
  check_3 <= t = "0011";
  check_4 <= f3(0) and not f3(2);
  check_5 <= f3 = (true, false, false);
  check_6 <= f2(u) = u + 1;
  process (all)
    variable w : A12;
    variable w2 : A16;
  begin
    w := V12;
    w2 := A16(bit_vector'("101") & bit_vector(w));
    check_7 <= w(M5 to M6) = A1'(a(1), a(2)) and w(M4) = a(0);
    check_8 <= w2(M4 to M6) = w and w2(M1 to M3) = A1'("101");
  end process;
  check_9 <= f4(1) = 1 and f4(3) = 3;
  process (all)
    variable l : bdn := (false, false, true, true);
    variable s : SEV_PART;
    variable c : C_PART;
  begin
    check_10 <= not l(4) and l(1);
    s := SEV_PART'(ERROR => a(0), WARNING | FAILURE => '1');
    c := C_PART'(2 => a(1), 1 => '0', others => '1');
    check_11 <= s(ERROR) = a(0) and s(WARNING) = '1' and s(FAILURE) = '1';
    check_12 <= c(1) = '0' and c(2) = a(1) and c(3) = '1' and c(5) = '1';
  end process;
  process (all)
    variable xd : IX_DN := (1, 2, 3);
    variable xu : IX_UP := (1, 2, 3);
  begin
    xd(3) := to_integer(u);
    xu(1) := to_integer(u);
    check_13 <= xd = xu and not (xd /= xu) and xd(1) = 3;
  end process;
  -- A positional initializer of a DESCENDING integer_vector keeps its left
  -- element at the left index, whatever the element width (GHDL: v(2) = 1,
  -- v(0) = 3).
  process (all)
    variable v : integer_vector(2 downto 0) := (1, 2, 3);
  begin
    v(1) := to_integer(u);
    check_14 <= v(2) = 1 and v(0) = 3 and v(1) = to_integer(u);
  end process;
end architecture;
