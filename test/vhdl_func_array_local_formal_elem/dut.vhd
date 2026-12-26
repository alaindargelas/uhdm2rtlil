-- Array locals of a function evaluated at compile time (#2423): an element
-- type sized by the call's formals (nvc issue94), and a whole unconstrained
-- array of bit_vector elements returned (nvc 1.23.1: 111111 001001 100010).
-- `return y(k)` is ONE element: it measured (shiftw + 1) one-bit elements,
-- which q's four bits hid (5 bits for 4) and r's six do not (3 for 6; was
-- the refusal test vhdl_eval_elem_width_refused).
package vhdl_func_array_local_formal_elem_pkg is
  type bva is array (natural range <>) of bit_vector(5 downto 0);
  function sel (dataw : integer; shiftw : integer; k : integer) return bit_vector;
  function table (n : integer) return bva;
end package;

package body vhdl_func_array_local_formal_elem_pkg is
  function sel (dataw : integer; shiftw : integer; k : integer) return bit_vector is
    type bit_vector_array is array (natural range <>) of bit_vector(dataw - 1 downto 0);
    variable y : bit_vector_array(0 to shiftw);
  begin
    y(0) := (others => '1');
    y(1) := (others => '0');
    y(2) := (0 => '1', others => '0');
    return y(k);
  end function;

  function table (n : integer) return bva is
    variable r : bva(0 to n - 1);
  begin
    r(0) := "111111";
    r(1) := "001001";
    r(2) := "100010";
    return r;
  end function;
end package body;

use work.vhdl_func_array_local_formal_elem_pkg.all;

entity vhdl_func_array_local_formal_elem is
  port (a  : in  bit_vector(5 downto 0);
        y0 : out bit_vector(5 downto 0);
        y1 : out bit_vector(5 downto 0);
        y2 : out bit_vector(5 downto 0);
        q  : out bit_vector(3 downto 0);
        r  : out bit_vector(5 downto 0));
end entity;

architecture rtl of vhdl_func_array_local_formal_elem is
  constant T : bva(0 to 2) := table(3);
begin
  y0 <= a xor T(0);
  y1 <= a xor T(1);
  y2 <= a xor T(2);
  q  <= a(3 downto 0) xor sel(4, 4, 0) xor sel(4, 4, 1) xor sel(4, 4, 2);   -- xor "1110"
  r  <= a xor sel(6, 2, 0) xor sel(6, 2, 2);                                 -- xor "111110"
end architecture;
