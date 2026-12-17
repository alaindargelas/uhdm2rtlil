-- A slice of an array constant, and a whole one, as an initial value and
-- as a value (#2193).  The slice cut 4 BITS of the constant, not 4
-- elements, so s3 read 0; and a whole constant copied to an array signal
-- came out element-reversed (s1(0) = 8), the constant's folded value
-- keeping its left element at the MSB end and a signal at the LSB end.
entity vhdl_signal_init_const_slice is
  port (i          : in  natural range 0 to 3;
        a, b, d, e : out integer range 0 to 15);
end entity;
architecture x of vhdl_signal_init_const_slice is
  type arr_t is array (natural range <>) of integer range 0 to 15;
  constant c  : arr_t(0 to 9) := (0, 1, 2, 3, 4, 5, 6, 7, 8, 9);
  constant c4 : arr_t(0 to 3) := (5, 6, 7, 8);
  signal s1, s2 : arr_t(0 to 3);
  signal s3 : arr_t(0 to 3) := c(5 to 8);
  signal s4 : arr_t(0 to 3) := c4;
begin
  s1 <= c4;
  s2 <= c(5 to 8);
  a <= s1(i);
  b <= s2(i);
  d <= s3(i);
  e <= s4(i);
end architecture;
