-- #2414: array results of VHDL functions whose elements are composite.
--  * an INLINED call returning an aggregate of a DESCENDING constrained
--    type: gd(p, q, r)(2) and gd(p, q, r) = (p, q, r) read the elements
--    mirrored;
--  * a returned DESCENDING local (ld) was handed over in its object
--    layout: assigned to a descending target it came out mirrored;
--  * `int_vector'(a, b) & c` of an UNCONSTRAINED return took the scalar c
--    at its own width (one element too many), folded and inlined.
entity vhdl_func_array_result_layout is
  port (p, q, r : in integer range 0 to 15;
        z4, z6, z7 : out boolean;
        l2, l0, s2, s0 : out integer range 0 to 15;
        y0, y1, y2, w2, w0 : out integer range 0 to 15;
        k0, k2 : out integer range 0 to 31);
end entity;
architecture a of vhdl_func_array_result_layout is
  type int_vector is array (natural range <>) of integer range 0 to 15;
  subtype int_vec_d is int_vector(2 downto 0);
  function gd (a, b, c : integer) return int_vec_d is
  begin
    return (a, b, c);
  end function;
  function ld (a, b, c : integer) return int_vec_d is
    variable v : int_vec_d;
  begin
    v := (a, b, c);
    return v;
  end function;
  function fd (a, b, c : integer) return int_vector is
  begin
    return int_vector'(a, b) & c;
  end function;
  signal sd : int_vec_d;
begin
  z4 <= gd(p, q, r) = (q, p, r);
  z6 <= gd(p, q, r)(2) = q;
  z7 <= gd(p, q, r)(0) = q;
  l2 <= ld(p, q, r)(2);
  l0 <= ld(p, q, r)(0);
  sd <= ld(p, q, r);
  s2 <= sd(2);
  s0 <= sd(0);
  process (all)
    variable v : int_vector(0 to 2);
    variable w : int_vector(2 downto 0);
    variable k : int_vector(0 to 2);
  begin
    v := fd(p, q, r);
    w := fd(p, q, r);
    k := fd(1, 2, 3);
    y0 <= v(0); y1 <= v(1); y2 <= v(2);
    w2 <= w(2); w0 <= w(0);
    k0 <= k(0) + p; k2 <= k(2) + p;
  end process;
end architecture;
