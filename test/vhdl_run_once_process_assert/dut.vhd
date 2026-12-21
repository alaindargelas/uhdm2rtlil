-- A `process (all)` that reads no signal runs once, at time 0 (#2247), so a
-- variable read before it is written holds its initial value.  An `assert`
-- or a `report` in the process made the sensitivity scan count a read
-- (an unlisted node kind), the process lost its run-once lowering and
-- `v := not v` became a combinational loop (GHDL VESTs tc1914 .. tc1925 and
-- 28 more Cob cases).  What an assert or report NAMES is still scanned: a
-- signal there is in the `all` set.
-- Run once, the process goes through the interpreter, which negated a
-- one-bit `not TRUE` as ~1 = -2 (true) and read a 64-bit INTEGER'HIGH loop
-- bound as -1, so `for I in INTEGER'HIGH to 0` ran (VESTs tc1265, tc1548).
entity vhdl_run_once_process_assert is
  port (a : in bit_vector(3 downto 0);
        y : out bit_vector(3 downto 0);
        y2 : out bit_vector(1 downto 0));
end entity;
architecture rtl of vhdl_run_once_process_assert is
  signal r : bit_vector(3 downto 0);
  signal c_not, c_loop : boolean;
begin
  p: process (all) is
    variable v : bit_vector(3 downto 0) := "0101";
  begin
    v := not v;
    r <= v;
    assert v = "1010" report "v is not 1010" severity note;
    report "run once";
  end process;
  q: process (all) is
    variable n : integer := 0;
  begin
    c_not <= true;
    c_loop <= true;
    if not (TRUE) then
      c_not <= false;
    end if;
    for I in INTEGER'HIGH to 0 loop
      c_loop <= false;
      n := 1;
    end loop;
  end process;
  y <= r xor a;
  y2(1) <= a(1) when c_not else not a(1);
  y2(0) <= a(0) when c_loop else not a(0);
end architecture;
