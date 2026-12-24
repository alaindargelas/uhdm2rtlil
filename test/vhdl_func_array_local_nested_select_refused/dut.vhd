-- `r(i)(j) := x` into a VHDL function's local `r : x'subtype` of an
-- unconstrained array of vectors (nvc conv14 / array9): the select writer
-- cannot place the element, and the write was dropped with a warning, so
-- the function returned what it never wrote.  Refused by name.  A local
-- declared with its own range (vhdl_func_array_local_nested_select) is read.
entity vhdl_func_array_local_nested_select_refused is
  port (a : in bit_vector(3 downto 0); y : out bit_vector(3 downto 0));
end entity;
architecture rtl of vhdl_func_array_local_nested_select_refused is
  type t_bv_array is array (natural range <>) of bit_vector;
  function inv (x : t_bv_array) return t_bv_array is
    variable r : x'subtype;
  begin
    for i in x'range loop
      for j in x(x'left)'range loop
        r(i)(j) := not x(i)(j);
      end loop;
    end loop;
    return r;
  end function;
  signal s, n : t_bv_array(1 to 2)(1 to 2);
begin
  s <= (a(3 downto 2), a(1 downto 0));
  n <= inv(s);
  y <= n(1) & n(2);
end architecture;
