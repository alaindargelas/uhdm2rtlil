-- One index into a VHDL STRING signal is a CHARACTER, 8 bits (#2311):
-- z(2) on string(1 to 3) read bit 2.  A constant index, a dynamic one, and
-- an element write.
entity vhdl_string_signal_select is
  port ( i : in natural range 0 to 2; c, m : in natural range 0 to 255;
         o, o2, o3 : out natural range 0 to 255 );
end entity;
architecture a of vhdl_string_signal_select is
  signal z : string(1 to 3) := "abc";
  signal q : string(1 to 3);
begin
  process (all) begin
    q <= "xyz";
    q(2) <= character'val(c);
  end process;
  o <= (character'pos(z(i + 1)) + m) mod 256;
  o2 <= character'pos(q(2));
  o3 <= character'pos(q(i + 1));
end architecture;
