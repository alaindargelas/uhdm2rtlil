-- Writes to an integer_vector FIELD of a function-local record (#2338):
-- an element write (`r.f(i) := ...`) and a whole-field aggregate
-- (`r.f := (...)`) were lost, folded at compile time or inlined, and the
-- function returned the field all zero.  A bit_vector field already worked
-- (#2207).
entity vhdl_func_record_intvec_field_write is
  port ( a, b : in integer range -100 to 100;
         k : in integer range 0 to 2;
         o1, o2, o3, o4 : out integer range -200 to 200 );
end entity;
architecture rtl of vhdl_func_record_intvec_field_write is
  type rec_t is record
    f : integer_vector(1 to 3);
  end record;
  function f_idx return rec_t is
    variable r : rec_t;
  begin
    r.f(1) := 7; r.f(2) := -8; r.f(3) := 9;
    return r;
  end function;
  function g_idx (x, y : integer) return rec_t is
    variable r : rec_t;
  begin
    r.f(1) := x; r.f(2) := 2; r.f(3) := y;
    return r;
  end function;
  function f_agg return rec_t is
    variable r : rec_t;
  begin
    r.f := (-1, 20, 30);
    return r;
  end function;
  function g_agg (x : integer) return rec_t is
    variable r : rec_t;
  begin
    r.f := (5, x, 6);
    return r;
  end function;
  signal s1 : rec_t := (f => (0, 0, 0));
  signal s2 : rec_t := (f => (0, 0, 0));
  signal s3 : rec_t := (f => (0, 0, 0));
  signal s4 : rec_t := (f => (0, 0, 0));
begin
  s1 <= f_idx;     o1 <= s1.f(k + 1) + a;
  s2 <= g_idx(a, b); o2 <= s2.f(k + 1);
  s3 <= f_agg;     o3 <= s3.f(k + 1) + b;
  s4 <= g_agg(b);  o4 <= s4.f(k + 1);
end architecture;
