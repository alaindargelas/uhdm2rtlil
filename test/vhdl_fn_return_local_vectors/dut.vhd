-- A function returning an unconstrained bit_vector / integer_vector from a
-- constrained LOCAL variable (#2205): the result was one bit / one element,
-- and the integer_vector local's element writes were misplaced.
entity vhdl_fn_return_local_vectors is
  port (a      : in  bit_vector(2 downto 0);
        n      : in  integer range 0 to 100;
        y      : out bit_vector(2 downto 0);
        e1, e3 : out integer range 0 to 200);
end entity;
architecture x of vhdl_fn_return_local_vectors is
  function cp(v : bit_vector(2 downto 0)) return bit_vector is
    variable rv : bit_vector(2 downto 0);
  begin
    rv := v;
    return rv;
  end function;
  function iota(k : integer) return integer_vector is
    variable rv : integer_vector(1 to 3);
  begin
    for i in 1 to 3 loop
      rv(i) := k + i;
    end loop;
    return rv;
  end function;
  signal s : integer_vector(1 to 3);
begin
  y <= cp(a);
  s <= iota(n);
  e1 <= s(1);
  e3 <= s(3);
end architecture;
