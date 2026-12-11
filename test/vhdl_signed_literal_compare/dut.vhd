-- A VHDL string literal has no type of its own: compared with a
-- numeric_std SIGNED it is a SIGNED of its own length (GHDL outvlg/oper01).
-- Read as an unsized unsigned SystemVerilog literal, `vs <= "010"` was an
-- unsigned comparison and `-vs >= "110"` was computed at 32 bits, so
-- -(-4) on 3 bits came out +4 instead of wrapping to -4.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_signed_literal_compare is
  port (v : in std_logic_vector(2 downto 0);
        le_s, ge_neg, lt_s, gt_s, le_u, mixed : out std_logic);
end vhdl_signed_literal_compare;

architecture behav of vhdl_signed_literal_compare is
  signal vs : signed(2 downto 0);
  signal vu : unsigned(2 downto 0);
begin
  vs <= signed(v);
  vu <= unsigned(v);
  le_s   <= '1' when vs <= "010" else '0';
  ge_neg <= '1' when -vs >= "110" else '0';
  lt_s   <= '1' when "101" < vs else '0';
  gt_s   <= '1' when vs > b"000" else '0';
  le_u   <= '1' when vu <= "110" else '0';
  mixed  <= '1' when (vs <= "010") xor (vu <= "110") else '0';
end behav;
