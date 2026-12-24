-- std_logic_arith SHL / SHR folded as constants: inside a run-once process
-- (a process that reads no signal) and in a function evaluated for a
-- constant.  Values from nvc 1.23.1.
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;

entity vhdl_std_logic_arith_shift_const is
  port (
    c_shl, c_shr, c_sshr : out boolean;
    p_shl                : out unsigned(3 downto 0);
    k_fn, k_shl          : out unsigned(3 downto 0);
    k_sshr               : out signed(3 downto 0);
    k_eq                 : out boolean
  );
end entity;

architecture rtl of vhdl_std_logic_arith_shift_const is
  function f(x : unsigned(3 downto 0)) return unsigned is
    variable t : unsigned(3 downto 0);
  begin
    t := shl(x, unsigned'("10"));
    return t;
  end function;
  constant K1 : unsigned(3 downto 0) := f(x"5");
  constant K2 : unsigned(3 downto 0) := shl(unsigned'(x"7"), unsigned'("01"));
  constant K3 : signed(3 downto 0)   := shr(signed'(x"9"), unsigned'("10"));
  constant KE : boolean := shl(unsigned'(x"5"), unsigned'("10")) = unsigned'(x"4");
begin
  -- Reads no signal: evaluated once.  The comparisons read the variables'
  -- 4-bit values, so 0101 shifted left by 2 is 0100.
  process (all)
    variable v, s, n : unsigned(3 downto 0);
    variable sv      : signed(3 downto 0);
  begin
    v := x"5"; n := x"2"; sv := signed'(x"9");
    c_shl  <= shl(v, n) = unsigned'(x"4");
    c_shr  <= shr(v, n) = unsigned'(x"1");
    c_sshr <= shr(sv, n) = signed'(x"E");
    p_shl  <= shl(v, n);
  end process;
  k_fn <= K1; k_shl <= K2; k_sshr <= K3; k_eq <= KE;
end architecture;
