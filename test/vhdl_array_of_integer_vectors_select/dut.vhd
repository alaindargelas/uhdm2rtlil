-- s(i)(j) on a VHDL array SIGNAL whose element is an array of integers
-- (#2320): element j of row i, constant or dynamic, read and written.  The
-- reader took a dynamic j as a BIT of s(i), and `(others => (others => n))`
-- filled each integer with bit 0 of n.  A nested positional aggregate
-- (assigned, a signal's initial value, a constant read whole) packed each
-- row first-at-MSB, so s(i)(j) read element 3 - j.  A process VARIABLE of
-- that shape is read when written element by element or by one `others`
-- fill (vhdl_array_of_arrays_var_others_fill); a fold writing r(k)(m) is
-- still refused (vhdl_array_of_arrays_fold_refused).
entity vhdl_array_of_integer_vectors_select is
  port ( a, b : in integer range -100 to 100;
         i : in integer range 0 to 1; j, k : in integer range 0 to 2;
         o1, o2, o3, o4 : out integer range -100 to 100;
         o5, o6, o7 : out integer range -200 to 200 );
end entity;
architecture test of vhdl_array_of_integer_vectors_select is
    type MemBlockType is array (integer range <>) of integer_vector;
    signal u : MemBlockType(1 to 2)(1 to 3) := (others => (others => 0));
    signal s : MemBlockType(1 to 2)(1 to 3) := (others => (others => 0));
    signal f : MemBlockType(1 to 2)(1 to 3) := (others => (others => 0));
    constant lit : MemBlockType(1 to 2)(1 to 3) := ((1, 2, 3), (4, 5, 6));
    signal g : MemBlockType(1 to 2)(1 to 3) := lit;
    signal h : MemBlockType(1 to 2)(1 to 3) := ((10, 20, 30), (40, 50, 60));
    signal c : MemBlockType(1 to 2)(1 to 3) := (others => (others => 0));
begin
    u(1) <= (a, b, 7);
    u(2) <= (b, a, -3);
    o1 <= u(i + 1)(j + 1);
    process (all) begin
      s <= (others => (others => 5));
      s(i + 1)(j + 1) <= a;
    end process;
    o2 <= s(2)(k + 1);
    f <= (others => (others => b));
    o3 <= f(i + 1)(k + 1);
    o4 <= u(2)(k + 1);
    o5 <= g(i + 1)(k + 1) + a;
    o6 <= h(i + 1)(k + 1) + a;
    c <= ((a, 2, 3), (4, b, 6));
    o7 <= c(i + 1)(j + 1) + 50;
end architecture;
