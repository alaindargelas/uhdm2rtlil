-- A procedure that writes its unconstrained OUT vector formal one element
-- at a time.  Element k of the formal is element k of the actual, whatever
-- the actual's direction.  On main:
-- - with an ASCENDING actual, fl(0) := ... wrote fl(1), in straight-line
--   code and in a loop;
-- - when the caller's variable had the formal's NAME (fl), the loop's
--   writes went to the caller's variable, and the formal's copy-out then
--   overwrote it with X.
-- On main the straight-line calls also drove the INPUT actual (two drivers
-- of aa(0)), which made those proofs vacuous: check -assert catches it.
-- nvc 1.23.1: every check is TRUE.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_proc_out_formal_elem_write is
  port (aa : in std_logic_vector(0 to 1); ad : in std_logic_vector(1 downto 0);
        ba : in std_logic_vector(3 to 5); bd : in std_logic_vector(5 downto 3);
        check_1, check_2, check_3, check_4, check_5, check_6 : out boolean);
end;
architecture rtl of vhdl_proc_out_formal_elem_write is
  procedure cpf (constant x : std_logic_vector; variable fl : out std_logic_vector) is
  begin
    fl(0) := x(0);
    fl(1) := x(1);
  end procedure;
  procedure cpl (constant x : std_logic_vector; variable fl : out std_logic_vector) is
  begin
    for i in x'range loop
      fl(i) := x(i);
    end loop;
  end procedure;
begin
  -- straight-line element writes
  process (aa) is
    variable va : std_logic_vector(0 to 1);
  begin
    cpf(aa, va);
    check_1 <= va(0) = aa(0) and va(1) = aa(1);
  end process;
  process (ad) is
    variable vd : std_logic_vector(1 downto 0);
  begin
    cpf(ad, vd);
    check_2 <= vd(0) = ad(0) and vd(1) = ad(1);
  end process;
  -- a loop, the caller's variable named as the formal
  process (aa) is
    variable fl : std_logic_vector(0 to 1);
  begin
    cpl(aa, fl);
    check_3 <= fl(0) = aa(0) and fl(1) = aa(1);
  end process;
  process (ad) is
    variable fl : std_logic_vector(1 downto 0);
  begin
    cpl(ad, fl);
    check_4 <= fl(0) = ad(0) and fl(1) = ad(1);
  end process;
  -- a loop over ranges that do not start at 0
  process (ba) is
    variable wa : std_logic_vector(3 to 5);
  begin
    cpl(ba, wa);
    check_5 <= wa(3) = ba(3) and wa(4) = ba(4) and wa(5) = ba(5);
  end process;
  process (bd) is
    variable wd : std_logic_vector(5 downto 3);
  begin
    cpl(bd, wd);
    check_6 <= wd(3) = bd(3) and wd(4) = bd(4) and wd(5) = bd(5);
  end process;
end;
