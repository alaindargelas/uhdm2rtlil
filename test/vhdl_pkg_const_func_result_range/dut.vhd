-- 'ascending, 'left and 'right of a constant whose value is a function
-- result: f returns v(l-1 downto 0), a DESCENDING slice, so c and d are
-- "downto" objects (LRM 5.3.2.2: an unconstrained constant takes the
-- index range of its value).  e takes its range from a string literal:
-- ascending, from bit_vector'left = 0.  read_uhdm gave the PACKAGE
-- deferred constant c an ascending 0-based range: c'ascending TRUE,
-- c'left 0 (#2573, NvcRegressCob issue57 check_1).
-- nvc 1.23.1: asc_c=false asc_d=false asc_e=true left_c=4 left_d=4
-- left_e=0 right_c=0; c2 := f(X"1A", 5) is "11010", 4 downto 0: b4 = bl =
-- '1', b0 = '0'.
package pk is
    constant c : bit_vector;
    constant c2 : bit_vector;
    function f (i : bit_vector; l : integer range 1 to integer'high) return bit_vector;
end package pk;
package body pk is
    function f (i : bit_vector; l : integer range 1 to integer'high) return bit_vector is
        variable v : bit_vector(i'length-1 downto 0);
    begin
        v := i;
        return v(l-1 downto 0);
    end function f;
    constant c : bit_vector := f(X"1F", 5);
    constant c2 : bit_vector := f(X"1A", 5);
end package body pk;
use work.pk.all;
entity vhdl_pkg_const_func_result_range is
  port (asc_c, asc_d, asc_e : out boolean; left_c, left_d, left_e, right_c : out integer; b4, b0, bl : out bit);
end entity;
architecture a of vhdl_pkg_const_func_result_range is
  constant d : bit_vector := f(X"1F", 5);
  constant e : bit_vector := "11111";
begin
  asc_c <= c'ascending; asc_d <= d'ascending; asc_e <= e'ascending;
  left_c <= c'left; left_d <= d'left; left_e <= e'left; right_c <= c'right;
  b4 <= c2(4); b0 <= c2(0); bl <= c2(c2'left);
end architecture;
