-- One process drives two outputs: check_1 reads integer'image of a run-time
-- value, which read_uhdm does not build (simulation-only state, #2190), and
-- check_2 does not.  By default the read is refused.  Under
-- `read_uhdm -simonly-poison` the 'image is a poison cell instead, the
-- uhdm_poison pass reports check_1 as reading it, and check_2 -- required
-- with -require-outputs -- is imported as usual and proves (#2294).
-- nvc 1.23.1: check_1 and check_2 are TRUE for every input.
entity vhdl_simonly_poison is
  port ( sel, a, b : in boolean; check_1, check_2 : out boolean );
end entity;
architecture a of vhdl_simonly_poison is
begin
  process (sel, a, b) is
    variable x : integer;
  begin
    if sel then x := 12; else x := -3; end if;
    check_1 <= integer'image(x) = "12" when sel else integer'image(x) = "-3";
    check_2 <= (a and b) = (b and a);
  end process;
end architecture;
