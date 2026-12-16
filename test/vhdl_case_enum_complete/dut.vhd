-- A VHDL case with no `others` covers every value of its selector's type
-- (#2141): an encoding no value names never occurs, so the process is
-- combinational, not a latch.  An enumeration of three literals and an
-- integer range 0 to 2, both in two bits.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_case_enum_complete is
  port (s    : in  std_logic_vector(1 downto 0);
        a, b : in  std_logic;
        y, z : out std_logic);
end entity;

architecture rtl of vhdl_case_enum_complete is
  type t is (X0, X1, X2);
  signal e : t;
  signal k : integer range 0 to 2;
begin
  e <= X1 when s = "01" else X2 when s(1) = '1' else X0;
  k <= 2 when s = "10" else 1 when s(0) = '1' else 0;

  process (all)
  begin
    case e is
      when X0 => y <= a;
      when X1 => y <= b;
      when X2 => y <= a xor b;
    end case;
  end process;

  process (all)
  begin
    case k is
      when 0 => z <= a and b;
      when 1 => z <= a or b;
      when 2 => z <= not a;
    end case;
  end process;
end architecture;
