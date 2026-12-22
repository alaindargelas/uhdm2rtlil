-- `sum` folds to "0011", returned through a local of numeric_bit's unsigned
-- (an ARRAY of bit, descending).  The fold converted it to the layout of an
-- array of multi-bit elements and `sum = to_unsigned(3, 4)` read "1100"
-- (#2379, Vhdl2019Cob nvc gensub7).
library ieee; use ieee.numeric_bit.all;
entity v3 is
  port (y1, y2 : out unsigned(3 downto 0); check_1, check_2, check_3 : out boolean);
end entity;
architecture test of v3 is
  type ubv is array (natural range <>) of bit;
  function sum return unsigned is
    variable rv : unsigned(3 downto 0) := to_unsigned(0, 4);
  begin
    rv := "0011";
    return rv;
  end function;
  function inc return unsigned is
    variable rv : unsigned(3 downto 0) := to_unsigned(0, 4);
  begin
    for i in 1 to 3 loop
      rv := rv + 1;
    end loop;
    return rv;
  end function;
  function f1 return ubv is
    variable rv : ubv(3 downto 0) := "0000";
  begin
    rv := "0011";
    return rv;
  end function;
begin
  y1 <= sum;
  y2 <= inc;
  check_1 <= sum = to_unsigned(3, 4);
  check_2 <= inc = to_unsigned(3, 4);
  check_3 <= f1(0) = '1' and f1(3) = '0';
end architecture;
