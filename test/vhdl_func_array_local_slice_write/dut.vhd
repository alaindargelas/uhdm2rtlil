-- Slice writes into an ARRAY variable of a function (#2288).
entity vhdl_func_array_local_slice_write is
  port (a, b : in integer range -100 to 100;
        c1, c2, c3, c4 : out boolean);
end entity;
architecture x of vhdl_func_array_local_slice_write is
  -- an aggregate into an ascending local
  function fa(p, q : integer) return integer_vector is
    variable rv : integer_vector(1 to 4) := (others => 0);
  begin
    rv(2 to 3) := (p, q);
    return rv;
  end function;
  -- an aggregate into a descending local
  function fd(p, q : integer) return integer_vector is
    variable rv : integer_vector(4 downto 1) := (others => 0);
  begin
    rv(3 downto 2) := (p, q);
    return rv;
  end function;
  -- a slice of another array variable into an ascending local
  function fs(p, q : integer) return integer_vector is
    variable w : integer_vector(0 to 1);
    variable rv : integer_vector(1 to 4) := (others => -1);
  begin
    w(0) := p; w(1) := q;
    rv(3 to 4) := w;
    return rv;
  end function;
  -- the edges of a descending local
  function fe(p, q : integer) return integer_vector is
    variable rv : integer_vector(3 downto 0) := (others => 9);
  begin
    rv(3 downto 3) := (0 => p);
    rv(1 downto 0) := (q, p);
    return rv;
  end function;
  signal sa, ss : integer_vector(1 to 4);
  signal sd : integer_vector(4 downto 1);
  signal se : integer_vector(3 downto 0);
begin
  sa <= fa(a, b);
  sd <= fd(a, b);
  ss <= fs(a, b);
  se <= fe(a, b);
  c1 <= sa(1) = 0 and sa(2) = a and sa(3) = b and sa(4) = 0;
  c2 <= sd(4) = 0 and sd(3) = a and sd(2) = b and sd(1) = 0;
  c3 <= ss(1) = -1 and ss(2) = -1 and ss(3) = a and ss(4) = b;
  c4 <= se(3) = a and se(2) = 9 and se(1) = b and se(0) = a;
end architecture;
