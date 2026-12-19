-- integer'image of a run-time value read by the design (#2190): refused, it was a constant.
entity vhdl_image_runtime_read is port ( sel : in boolean; check_1 : out boolean ); end entity;
architecture a of vhdl_image_runtime_read is
begin
  process (sel) is variable x : integer; begin
    if sel then x := 12; else x := -3; end if;
    check_1 <= integer'image(x) = "12" when sel else integer'image(x) = "-3";
  end process;
end architecture;
