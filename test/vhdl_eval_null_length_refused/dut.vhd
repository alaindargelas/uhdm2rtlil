-- 'length of a null-range array formal (nvc null3): the actual arrives
-- with the range (apple, banana) and one element's bits, so 'length read
-- 2, not 0 (#2424).  The range disagrees with the value's width, so the
-- fold is refused (#2420); nvc gives 0.
entity vhdl_eval_null_length_refused is
  port (o : out integer);
end;

architecture rtl of vhdl_eval_null_length_refused is
  type t is (apple, banana, cherry);
  type ta is array (t range <>) of integer;
  function len (a : ta) return integer is
  begin
    return a'length;
  end function;
  constant n : ta(apple downto banana) := (others => 0);
begin
  o <= len(n);
end;
