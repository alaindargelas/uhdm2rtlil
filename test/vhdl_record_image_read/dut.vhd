-- A record's 'image (VHDL-2019) of a run-time value read by the design (#2190): refused.
entity vhdl_record_image_read is port ( sel : in boolean; check_1 : out boolean ); end entity;
architecture a of vhdl_record_image_read is
  type t_pair is record x, y : integer; end record;
begin
  process (sel) is variable p : t_pair; begin
    if sel then p := (1, 2); else p := (-7, 30); end if;
    check_1 <= t_pair'image(p) = "(1,2)" when sel else t_pair'image(p) = "(-7,30)";
  end process;
end architecture;
