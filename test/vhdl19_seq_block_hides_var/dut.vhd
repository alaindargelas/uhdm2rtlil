-- A variable of a VHDL-2019 sequential block that HIDES a process variable
-- of the same name is its own object (#2216): inside the block `v` is the
-- 5-bit unsigned, outside it the std_logic.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl19_seq_block_hides_var is
  port (a : in  std_logic_vector(3 downto 0);
        b : in  std_logic;
        y : out std_logic_vector(4 downto 0);
        z : out std_logic);
end entity;
architecture rtl of vhdl19_seq_block_hides_var is
begin
  process (all)
    variable v : std_logic;
    variable r : unsigned(4 downto 0);
  begin
    v := b;
    b1 : block is
      variable v : unsigned(4 downto 0) := "00001";
    begin
      v := v + unsigned('0' & a);
      r := v + 1;
    end block b1;
    y <= std_logic_vector(r);
    z <= v xor a(0);
  end process;
end architecture;
