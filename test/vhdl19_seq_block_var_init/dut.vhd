-- A variable of a VHDL-2019 sequential block starts at its initial value on
-- EVERY entry to the block (#2217), in a combinational and in a clocked
-- process: w reads 7 before its write, c restarts at 3 on each clock edge.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl19_seq_block_var_init is
  port (clk    : in  std_logic;
        a      : in  std_logic_vector(3 downto 0);
        y1, y2 : out std_logic_vector(3 downto 0);
        q      : out std_logic_vector(3 downto 0));
end entity;
architecture rtl of vhdl19_seq_block_var_init is
begin
  process (all)
  begin
    b1 : block is
      variable w : unsigned(3 downto 0) := "0111";
    begin
      y1 <= std_logic_vector(w + unsigned(a));
      w := unsigned(a);
      y2 <= std_logic_vector(w xor "0101");
    end block b1;
  end process;

  process (clk)
  begin
    if rising_edge(clk) then
      b2 : block is
        variable c : unsigned(3 downto 0) := "0011";
      begin
        c := c + unsigned(a);
        q <= std_logic_vector(c);
      end block b2;
    end if;
  end process;
end architecture;
