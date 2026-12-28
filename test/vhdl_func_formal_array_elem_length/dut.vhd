-- A function formal bound to an ELEMENT of an array signal takes the
-- element's range, not the array's (#2508): `x'length` of M(0) is 8, the
-- element's bits, not M's 4 elements.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_func_formal_array_elem_length is
  port (a  : in  std_logic_vector(7 downto 0);
        b  : in  std_logic_vector(0 to 5);
        y  : out std_logic_vector(7 downto 0);
        yl : out integer range 0 to 15;
        yb : out std_logic_vector(5 downto 0);
        yf : out integer range 0 to 15;
        yr : out std_logic);
end entity;
architecture rtl of vhdl_func_formal_array_elem_length is
  function f(x : std_logic_vector) return unsigned is
    variable r : unsigned(x'length - 1 downto 0);
  begin
    r := unsigned(x);
    return r;
  end function;
  function len(x : std_logic_vector) return integer is
  begin
    return x'length;
  end function;
  function lft(x : std_logic_vector) return integer is
  begin
    return x'left;
  end function;
  function rev(x : std_logic_vector) return std_logic_vector is
    variable r : std_logic_vector(x'length - 1 downto 0);
  begin
    for i in x'range loop
      r(i - x'low) := x(x'high - (i - x'low));
    end loop;
    return r;
  end function;
  type M_type is array (3 downto 0) of std_logic_vector(7 downto 0);
  type N_type is array (1 to 2) of std_logic_vector(0 to 5);
  signal M : M_type;
  signal N : N_type;
begin
  M(0) <= a;
  M(3) <= not a;
  N(2) <= b;
  N(1) <= (others => '0');
  y  <= std_logic_vector(f(M(0)));
  yl <= len(M(3));
  yb <= rev(N(2));
  yf <= lft(N(2)) + 10;
  yr <= std_logic(f(M(3))(7));
end architecture;
