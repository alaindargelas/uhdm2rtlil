-- A function that returns its unconstrained integer_vector formal whole
-- (`return x;`) is as wide as its actual: it gave only the first element
-- (#2394), so `id(p) = p` compared p with p's first 64 bits.  Here id(p) = r holds
-- exactly when a = b.
entity vhdl_func_return_unconstrained_array_formal is
  port (a, b : in  integer range -1000 to 1000;
        y4, y5 : out integer;
        eq : out boolean);
end entity;

architecture rtl of vhdl_func_return_unconstrained_array_formal is
  function id (x : integer_vector) return integer_vector is
  begin
    return x;
  end function;
  signal p, r : integer_vector(4 to 5);
begin
  p <= (a, b);
  r <= (b, a);
  process (all)
    variable q : integer_vector(4 to 5);
  begin
    q := id(p);
    y4 <= q(4);
    y5 <= q(5);
  end process;
  eq <= id(p) = r;
end architecture;
