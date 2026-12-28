-- A `process (all)` that reads no signal runs once.  A call of a PURE
-- function reads only its arguments (LRM 4.1), but every user call counted
-- as a signal read: the process was lowered as combinational logic and
-- `b <= v` read the variable's FINAL value (X"0f", not X"05"), and a test
-- of a call after a later write saw that value too (NvcRegress func12).
entity vhdl_run_once_pure_call is
  port (a : in  bit_vector(15 downto 0);
        y : out bit_vector(15 downto 0));
end entity;

architecture rtl of vhdl_run_once_pure_call is
  function popcnt_high(value : in bit_vector(7 downto 0)) return natural is
    variable cnt : natural := 0;
  begin
    for i in 7 downto 4 loop
      if value(i) = '1' then cnt := cnt + 1; end if;
    end loop;
    return cnt;
  end function;
  signal b  : bit_vector(0 to 7);          -- expect X"05"
  signal c  : bit_vector(0 to 3);          -- expect "1010"
  signal n  : integer range 0 to 15;       -- expect 4
begin
  p: process (all) is
    variable v : bit_vector(0 to 7) := X"05";
  begin
    b <= v;
    c <= (others => '0');
    if popcnt_high(v) = 0 then c(0) <= '1'; end if;
    v := X"f0";
    n <= popcnt_high(v);
    if popcnt_high(v) = 4 then c(2) <= '1'; end if;
    v := X"0f";
  end process;
  y(7 downto 0)   <= a(7 downto 0) xor b xor X"05";
  y(11 downto 8)  <= a(11 downto 8) xor c xor "1010";
  y(15 downto 12) <= a(15 downto 12) when n = 4 else not a(15 downto 12);
end architecture;
