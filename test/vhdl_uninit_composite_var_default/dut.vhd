-- An uninitialised VHDL variable of a RECORD type starts at T'left
-- of every element: false / '0' for booleans and bits, the first literal of
-- an enumeration, the left bound of an integer range (here 1 for TWO).
-- Never written in a run-once process, it was left undriven and read x
-- (GHDL VESTs tc1028 .. tc951, the Cob triage's uninit-composite-var-default).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_uninit_composite_var_default is
  port (a : in bit_vector(1 downto 0);
        n : in unsigned(1 downto 0);
        y : out bit_vector(1 downto 0);
        m : out unsigned(1 downto 0));
end entity;
architecture rtl of vhdl_uninit_composite_var_default is
  type TWO is range 1 to 2;
  type COLOR is (RED, GREEN, BLUE);
  type R1 is record
    X1 : TWO;
    RE1 : boolean;
    C : COLOR;
  end record;
  signal r_x : unsigned(1 downto 0);
  signal r_b : bit_vector(1 downto 0);
begin
  p: process (all) is
    variable r : R1;
  begin
    r_x <= to_unsigned(integer(r.X1), 2);
    r_b(1) <= '1' when r.RE1 else '0';
    r_b(0) <= '1' when r.C = RED else '0';
  end process;
  y <= r_b xor a;
  m <= r_x + n;
end architecture;
