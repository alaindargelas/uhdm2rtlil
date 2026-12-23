-- A process constant of a bit_vector type whose value is a NAND / NOR of
-- other constants (GhdlVests tc1974): its value must fold, or a select
-- of it (`na(i)`, in an unrolled loop or at a run-time index) found no
-- value and no wire.
entity vhdl_const_nand_nor_select is
  port (sel : in integer range 1 to 4;
        check_1, check_2, check_3 : out boolean);
end entity;
architecture test of vhdl_const_nand_nor_select is
begin
  process (all)
    constant L  : bit_vector(1 to 4) := "0101";
    constant R  : bit_vector(1 to 4) := "0011";
    constant NA : bit_vector(1 to 4) := L nand R;
    constant NO : bit_vector(1 to 4) := L nor R;
    variable ok : boolean;
  begin
    ok := true;
    for i in 1 to 4 loop
      if NA(i) /= (L(i) nand R(i)) or NO(i) /= (L(i) nor R(i)) then
        ok := false;
      end if;
    end loop;
    check_1 <= ok;
    check_2 <= NA(1) = '1' and NA(4) = '0' and NO(1) = '1' and NO(2) = '0';
    check_3 <= sel < 1 or sel > 4 or NA(sel) = not (L(sel) and R(sel));
  end process;
end architecture;
