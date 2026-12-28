-- A `process (all)` that reads no signal runs once, through the reader's
-- integer interpreter.  An UNSIGNED / SIGNED `+` or `-` is an array the
-- width of its widest array operand -- an integer operand counts nothing,
-- and in std_logic_arith an UNSIGNED beside a SIGNED counts one bit more --
-- and wraps to it; the interpreter kept the plain integer, so `one - u0`
-- was -2, not "1110" (#2494, GhdlSynthCob sns02/sub01 check_8).  A
-- bit-vector variable holds its BITS: std_logic_arith's STD_LOGIC_VECTOR
-- overload `v5 := u0 - s0` stored -1 and compared unequal to "11111".
-- The numeric_std overloads are in a second entity (the two packages
-- declare two UNSIGNED types).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_run_once_unsigned_wrap_ns is
  port (d : out std_logic_vector(3 downto 0));
end entity;

architecture rtl of vhdl_run_once_unsigned_wrap_ns is
begin
  p: process (all) is
    variable u0 : unsigned(3 downto 0);
    variable u2 : unsigned(1 downto 0);
    variable s0 : signed(3 downto 0);
  begin
    u0 := x"3";
    u2 := "11";
    s0 := x"7";
    d <= "0000";
    if u0 - 4 = x"f" then d(0) <= '1'; end if;             -- natural: L'length
    if u2 - u0 = x"0" then d(1) <= '1'; end if;            -- max(2, 4) bits
    if u2 - 1 + u0 = x"5" then d(2) <= '1'; end if;        -- 2-bit 3 - 1, + 3
    if s0 + 1 = to_signed(-8, 4) then d(3) <= '1'; end if; -- 7 + 1 wraps
  end process;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;

entity vhdl_run_once_unsigned_wrap is
  port (a : in std_logic_vector(11 downto 0);
        y : out std_logic_vector(11 downto 0));
end entity;

architecture vhdl_run_once_unsigned_wrap of vhdl_run_once_unsigned_wrap is
  signal c1, c2, c3, c4, c5, c6, c7, c8 : boolean;
  signal d : std_logic_vector(3 downto 0);
begin
  p: process (all) is
    variable u0, u1, u5 : unsigned(3 downto 0);
    variable s0, s1     : signed(3 downto 0);
    variable v4         : std_logic_vector(3 downto 0);
    variable v5         : std_logic_vector(4 downto 0);
    variable one        : std_logic := '1';
  begin
    u0 := x"3";
    u1 := x"F";
    u5 := x"5";
    s0 := x"4";
    s1 := x"7";
    c1 <= one - u0 = unsigned'(x"e");             -- 1 - 3 wraps to 14
    c2 <= u0 - unsigned'(x"4") = unsigned'(x"f");  -- 3 - 4 wraps to 15
    c3 <= u1 + u0 = unsigned'(x"2");              -- 15 + 3 wraps to 2
    c4 <= u0 - 4 = unsigned'(x"f");               -- an integer operand
    c5 <= s1 + 1 < 0;                             -- 7 + 1 wraps to -8
    c6 <= u1 - s0 = signed'(b"0_1011");           -- 5 bits: 15 - 4 = 11
    v4 := u0 - u5;                                -- the SLV overload
    c7 <= v4 = "1110";
    v5 := u0 - s0;                                -- SLV, 5 bits: 3 - 4
    c8 <= v5 = "11111";
  end process;
  ns: entity work.vhdl_run_once_unsigned_wrap_ns port map (d => d);
  y(0) <= a(0) when c1 else not a(0);
  y(1) <= a(1) when c2 else not a(1);
  y(2) <= a(2) when c3 else not a(2);
  y(3) <= a(3) when c4 else not a(3);
  y(4) <= a(4) when c5 else not a(4);
  y(5) <= a(5) when c6 else not a(5);
  y(6) <= a(6) when c7 else not a(6);
  y(7) <= a(7) when c8 else not a(7);
  g: for i in 0 to 3 generate
    y(8 + i) <= a(8 + i) when d(i) = '1' else not a(8 + i);
  end generate;
end architecture;
