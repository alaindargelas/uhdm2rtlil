-- #2407: a select of a constrained array result of a function folded at
-- compile time read the mirrored element (get_c(5)(1) gave 7, not 6), and a
-- returned local initialised by a positional aggregate came out mirrored
-- (loc_c below), which made `loc_c(5)(0)` right only by two wrongs.
entity vhdl_call_result_select is
  port (p : in integer range 0 to 15;
        a1, a3, b0, b2, c0, c3, t0, t3 : out integer range 0 to 31);
end entity;
architecture a of vhdl_call_result_select is
  type c_array is array (0 to 3) of integer;
  type d_array is array (2 downto 0) of integer;
  function get_c (b : integer) return c_array is
  begin
    return (b, b + 1, b + 2, b + 3);
  end function;
  function get_d (b : integer) return d_array is
  begin
    return (b, b + 1, b + 2);
  end function;
  function loc_c (b : integer) return c_array is
    variable v : c_array := (b, b + 1, b + 2, b + 3);
  begin
    return v;
  end function;
  signal tc : c_array := (others => 0);
begin
  a1 <= get_c(5)(1) + p;   -- 6 + p
  a3 <= get_c(5)(3) + p;   -- 8 + p
  b0 <= get_d(5)(0) + p;   -- 7 + p
  b2 <= get_d(5)(2) + p;   -- 5 + p
  c0 <= loc_c(5)(0) + p;   -- 5 + p
  c3 <= loc_c(5)(3) + p;   -- 8 + p
  tc <= loc_c(3);
  t0 <= tc(0) + p;         -- 3 + p
  t3 <= tc(3) + p;         -- 6 + p
end architecture;
