-- A signal's initial value compares a function's integer'image with a
-- string literal (#2385, NvcUnit simp/ffold s15).  The compile-time
-- evaluator had no integer'image, so get_string(5) was 0, and the
-- initialiser was imported as an $eq cell, not a constant: the signal
-- fell back to FALSE.  c4 is FALSE for real, so a reader that makes every
-- comparison TRUE fails too.
entity vhdl_image_func_init is
  port (a : in bit_vector(3 downto 0);
        y : out bit_vector(3 downto 0));
end entity;
architecture rtl of vhdl_image_func_init is
  function get_string(x : integer) return string is
  begin
    return integer'image(x);
  end function;
  signal c1 : boolean := get_string(5) = "5";
  signal c2 : boolean := get_string(-42) = "-42";
  signal c3 : boolean := integer'image(17) = "17";
  signal c4 : boolean := get_string(7) = "77";
begin
  y(0) <= a(0) when c1 else not a(0);
  y(1) <= a(1) when c2 else not a(1);
  y(2) <= a(2) when c3 else not a(2);
  y(3) <= not a(3) when c4 else a(3);
end architecture;
