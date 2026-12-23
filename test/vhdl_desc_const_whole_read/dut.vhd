-- #2438: a DESCENDING array constant of multi-bit elements read whole.
-- The folded constant has its left (highest) element at the MSB, which is
-- already the layout of a descending array object (lowest index low); it
-- was converted to left-element-low as an ASCENDING one must be, so
--   * s <= C held the elements reversed (s(2) read C(0));
--   * U := uarr(C) (a conversion initialising another constant) too;
--   * sl <= C(2 downto 1), a slice, too;
--   * C = (x"01", x"02", x"03") must still compare equal, and an ascending
--     constant (sa <= A) and a constant actual (pick(C, 2)) keep working;
--   * a PACKAGE constant initialised by a conversion (`PU := puarr(PD)`,
--     GhdlGna issue2155) read 0: no module exists while a package is
--     imported, and its operand was taken as the first aggregate element.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
package vhdl_desc_const_whole_read_pkg is
  type parr is array (natural range <>) of std_ulogic_vector(7 downto 0);
  type puarr is array (natural range <>) of unsigned(7 downto 0);
  constant PD : parr(1 downto 0) := (1 => x"A5", 0 => x"3C");
  constant PU : puarr(PD'range) := puarr(PD);
  constant PA : parr(0 to 1) := (0 => x"C3", 1 => x"5A");
  constant PV : puarr(PA'range) := puarr(PA);
end package;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vhdl_desc_const_whole_read_pkg.all;
entity vhdl_desc_const_whole_read is
  port (k : in integer range 0 to 2;
        d : in std_logic_vector(7 downto 0);
        y_sig, y_cast, y_slice, y_asc, y_arg, y_pd, y_pa : out std_logic_vector(7 downto 0);
        y_eq : out std_logic);
end entity;
architecture rtl of vhdl_desc_const_whole_read is
  type arr is array (natural range <>) of std_logic_vector(7 downto 0);
  type uarr is array (natural range <>) of unsigned(7 downto 0);
  constant C : arr(2 downto 0) := (x"01", x"02", x"03");
  constant A : arr(0 to 2) := (x"11", x"22", x"33");
  constant U : uarr(C'range) := uarr(C);
  signal s : arr(2 downto 0);
  signal sl : arr(1 downto 0);
  signal sa : arr(0 to 2);
  function pick (x : arr; i : integer) return std_logic_vector is
  begin
    return x(i);
  end function;
begin
  s <= C;
  sl <= C(2 downto 1);
  sa <= A;
  y_sig <= s(k) xor d;
  y_cast <= std_logic_vector(U(k)) xor d;
  y_slice <= sl(k mod 2) xor d;
  y_asc <= sa(k) xor d;
  y_arg <= pick(C, k) xor pick(C, 2) xor d;
  y_pd <= std_logic_vector(PU(k mod 2)) xor d;
  y_pa <= std_logic_vector(PV(k mod 2)) xor d;
  y_eq <= d(0) when C = (x"01", x"02", x"03") else not d(0);
end architecture;
