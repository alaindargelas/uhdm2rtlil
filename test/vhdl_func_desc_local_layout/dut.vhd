-- One layout for a VHDL function's DESCENDING array local (#2414): its
-- element writes keep the element at the LEFT bound at the low end (#2205),
-- and its element reads, a positional aggregate assigned to it whole and
-- its return must agree.  `v(2) := a; return v(2)` on a `(2 downto 0)`
-- local returned c (the read took the lowest index first), and
-- `v := (a, b, c); return v` returned the elements reversed.  A local of a
-- named type (`v : ivd`) wrote 0-based.  And an unconstrained array
-- FORMAL, which holds its actual lowest index first, read `x(4)` of a
-- `(4 downto 2)` signal actual as x(2).
entity vhdl_func_desc_local_layout is
  port (p, q, r : in integer range 0 to 15;
        i       : in integer range 0 to 2;
        e2, e0, w2, w0, m2, m0, n2, n0, x2, x0, a0, a2, u, t, f4, f2, g : out integer range 0 to 15);
end;
architecture rtl of vhdl_func_desc_local_layout is
  type ivd is array (2 downto 0) of integer;
  type iva is array (0 to 2) of integer;
  type int_array is array (integer range <>) of integer;
  function fx (x : int_array; k : integer) return integer is
  begin
    return x(k);
  end function;
  -- aggregate assigned whole, returned whole
  function ld (a, b, c : integer) return ivd is
    variable v : ivd;
  begin
    v := (a, b, c);
    return v;
  end function;
  -- element writes, returned whole
  function le (a, b, c : integer) return ivd is
    variable v : ivd;
  begin
    v(2) := a; v(1) := b; v(0) := c;
    return v;
  end function;
  -- aggregate assigned whole, read by element
  function lin (a, b, c : integer; k : integer) return integer is
    variable v : ivd;
  begin
    v := (a, b, c);
    return v(k);
  end function;
  -- element writes, read by element
  function lie (a, b, c : integer; k : integer) return integer is
    variable v : ivd;
  begin
    v(2) := a; v(1) := b; v(0) := c;
    return v(k);
  end function;
  -- a range declared on the variable itself
  function linx (a, b, c : integer; k : integer) return integer is
    variable v : integer_vector(2 downto 0);
  begin
    v := (a, b, c);
    return v(k);
  end function;
  -- ascending, for contrast
  function lina (a, b, c : integer; k : integer) return integer is
    variable v : iva;
  begin
    v := (a, b, c);
    return v(k);
  end function;
  signal s, sl : ivd;
  signal b : int_array(4 downto 2) := (others => 0);
begin
  s <= ld(p, q, r); sl <= le(p, q, r);
  e2 <= s(2);  e0 <= s(0);  w2 <= sl(2); w0 <= sl(0);
  m2 <= lin(p, q, r, 2); m0 <= lin(p, q, r, 0);
  n2 <= lie(p, q, r, 2); n0 <= lie(p, q, r, 0);
  x2 <= linx(p, q, r, 2); x0 <= linx(p, q, r, 0);
  a0 <= lina(p, q, r, 0); a2 <= lina(p, q, r, 2);
  u  <= lin(p, q, r, i);  -- a runtime index
  t  <= lie(p, q, r, i);
  b  <= (p, q, r);
  f4 <= fx(b, 4); f2 <= fx(b, 2);
  g  <= fx(b, i + 2);
end;
