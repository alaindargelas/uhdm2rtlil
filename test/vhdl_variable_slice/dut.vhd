library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- A slice whose bounds are variables a constant apart, w(sd*8+7 downto sd*8)
-- (GhdlSynth memdp01/memmux04): a byte at a runtime offset.
entity vhdl_variable_slice is
  port (
    w    : in  std_logic_vector(31 downto 0);
    rsel : in  std_logic_vector(1 downto 0);
    b    : out std_logic_vector(7 downto 0));
end vhdl_variable_slice;

architecture rtl of vhdl_variable_slice is
begin
  process (w, rsel)
    variable sd : natural range 0 to 3;
  begin
    sd := to_integer(unsigned(rsel));
    b <= w(sd*8 + 7 downto sd*8);
  end process;
end rtl;
