-- A `process (all)` that reads no signal runs once, through the reader's
-- integer interpreter.  A slice of one of its own bit_vector variables is
-- taken through the variable's declared range: `s(4 to 7)` of a
-- `bit_vector(0 to 7)` is its RIGHT half.  Handed to the expression import
-- as a bare value, the slice lost the range and read the left half
-- (GhdlVests tc1932 / tc1086 / tc1092 / tc2011 then folded check_1 false).
entity vhdl_run_once_bitvec_slice is
  port (a : in bit_vector(7 downto 0);
        y : out bit_vector(7 downto 0));
end entity;

architecture rtl of vhdl_run_once_bitvec_slice is
  signal c : bit_vector(7 downto 0);
begin
  p: process (all) is
    variable s : bit_vector(0 to 7) := B"1110_1001";
    variable d : bit_vector(7 downto 0) := B"1110_1001";
    variable t : bit_vector(3 to 10) := B"0101_0011";
    variable k : integer;
  begin
    c <= (others => '0');
    if s(4 to 7) = B"1001" then c(0) <= '1'; end if;        -- ascending: right half
    if s(0 to 3) = B"1110" then c(1) <= '1'; end if;        -- ascending: left half
    if d(3 downto 0) = B"1001" then c(2) <= '1'; end if;
    if d(7 downto 4) = B"1110" then c(3) <= '1'; end if;
    if t(5 to 6) = B"01" then c(4) <= '1'; end if;          -- range not starting at 0
    k := 2;
    if s(k to k + 2) = B"101" then c(5) <= '1'; end if;     -- bounds from a variable
    if not (s(4 to 7) = B"1110") then c(6) <= '1'; end if;
    if t(10 to 10) = B"1" then c(7) <= '1'; end if;
  end process;
  y <= a xor not c;   -- every check holds: y = a
end architecture;
