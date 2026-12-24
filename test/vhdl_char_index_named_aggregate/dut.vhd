-- #2416: an unqualified NAMED aggregate assigned to a variable of a
-- character-indexed array type takes its element positions from the
-- variable's character range ('a' to 'e'), as the qualified form and an
-- integer-indexed variable do.
entity vhdl_char_index_named_aggregate is
  port (x : in bit; check_1, check_2, check_3, check_4, check_5 : out boolean);
end;
architecture a of vhdl_char_index_named_aggregate is
begin
  process (all)
    type CHAR_ARR is array (CHARACTER range <>) of bit;
    subtype CHAR_PART is CHAR_ARR ('a' to 'e');
    variable cv2, cv3 : CHAR_PART;
    variable iv : bit_vector(1 to 5);
  begin
    cv2 := ('a' => x, 'b' => '0', 'c' to 'e' => '1');
    check_1 <= cv2('a') = x and cv2('b') = '0';
    check_2 <= cv2('c') = '1' and cv2('d') = '1' and cv2('e') = '1';
    cv3 := CHAR_PART'('a' => x, 'b' => '0', 'c' to 'e' => '1');
    check_3 <= cv2 = cv3;
    cv2 := ('e' => x, others => '0');
    check_4 <= cv2('e') = x and cv2('a') = '0' and cv2('d') = '0';
    iv := (1 => x, 2 => '0', 3 to 5 => '1');
    check_5 <= iv(1) = x and iv(2) = '0' and iv(5) = '1';
  end process;
end;
