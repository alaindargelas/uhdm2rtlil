-- A slice of a VHDL string constant or process variable (`str(1 to 3)`)
-- indexes CHARACTERS, the left one at the MSB.  Surelog keeps no range on
-- the string type of `constant cs : string(1 to 25)`, and the reader read
-- the slice as bits 1..3: `cs(1 to 3) = "Thi"` was false (GhdlVests
-- tc1086 / tc1092).
entity vhdl_string_const_slice is
  port (a, b : in  bit;
        y1, y2, y3 : out bit);
end entity;

architecture rtl of vhdl_string_const_slice is
  constant cs : string(1 to 25) := "This is array slice check";
begin
  y1 <= a when cs(1 to 3) = "Thi" else not a;
  process (a, b)
    variable str : string(1 to 25) := "This is array slice check";
    variable w : string(1 to 2);
  begin
    w := str(6 to 7);
    if w = "is" then y2 <= a and b; else y2 <= a or b; end if;
    if str(15 to 19) = "slice" then y3 <= a xor b; else y3 <= '0'; end if;
  end process;
end architecture;
