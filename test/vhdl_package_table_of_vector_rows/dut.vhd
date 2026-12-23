-- A deferred package constant computed by a function over an array of
-- arrays of VECTORS, the shape of GhdlGna issue301's trellis tables (#2427).
--  * The evaluator took `v(i)(j)` as a BIT of row i, so `v(i)(0) := s`
--    wrote one bit.  `v(i)(j)(k)` and `v(i)(j)(hi downto lo)` select a bit
--    and a slice of that vector.
--  * `PP(j)` of a package constant read X in the evaluator (its value is on
--    the package's param_assigns), and a positional aggregate on a
--    descending range was read from the wrong end.
--  * `C(i)(j)` of the deferred constant (valued in the package body) was
--    dropped: the select names the declaration, which has no value.
-- nvc runs every check TRUE.
library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
package vhdl_package_table_of_vector_rows_pkg is
  type t_pp is array (1 downto 0) of natural;
  constant PP : t_pp := (5, 2);
  type t_base is array (1 downto 0) of std_logic_vector(2 downto 0);
  type t_all is array (3 downto 0) of t_base;
  function calc return t_all;
  constant C : t_all;
end package;
package body vhdl_package_table_of_vector_rows_pkg is
  function calc return t_all is
    variable v : t_all := (others => (others => (others => '0')));
    variable s0 : std_logic_vector(2 downto 0);
  begin
    for i in 3 downto 0 loop
      s0 := std_logic_vector(to_unsigned(i, 3));
      v(i)(0) := s0(1 downto 0) & '0';
      v(i)(1) := s0(1 downto 0) & '1';
    end loop;
    -- a bit and a slice of one vector, read back
    v(3)(1)(2) := '0';
    v(2)(0)(1 downto 0) := std_logic_vector(to_unsigned(PP(1), 2));
    v(1)(1)(0) := v(0)(1)(2);
    return v;
  end function;
  constant C : t_all := calc;
end package body;

library ieee; use ieee.std_logic_1164.all; use work.vhdl_package_table_of_vector_rows_pkg.all;
entity vhdl_package_table_of_vector_rows is
  port (i : in integer range 0 to 3;
        check_1, check_2, check_3, check_4, check_5 : out boolean);
end entity;
architecture rtl of vhdl_package_table_of_vector_rows is
begin
  check_1 <= C(0)(0) = "000" and C(0)(1) = "001" and C(1)(0) = "010";
  check_2 <= C(2)(1) = "101" and C(3)(0) = "110";
  check_3 <= C(3)(1) = "011";           -- bit 2 cleared
  check_4 <= C(2)(0) = "101";           -- slice from PP(1) = 5 -> "01"
  check_5 <= C(1)(1) = "010" and (C(i)(0)(0) = '0' or i = 2) and (C(i)(1)(0) = '1' or i = 1);
end architecture;
