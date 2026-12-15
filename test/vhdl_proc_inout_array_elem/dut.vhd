-- A procedure called under the edge with an ELEMENT of a process-variable
-- array as its inout actual, then the array read after the edge `if`
-- (GhdlSynth subprg02, #2027).  Four things had to hold:
--  * the edge cofactoring analyses a call with arguments (it refused);
--  * the array is not a memory, whose path dropped the call;
--  * the write-back lands on mem(n) at a RUNTIME index, and the later read
--    `na <= mem(n)` in the same clock sees it (a blocking variable write);
--  * the dynamic read of a flat unpacked array is one ELEMENT wide (it
--    read the whole array and shifted by n x 8).
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_proc_inout_array_elem is
  port (a   : std_logic_vector (3 downto 0);
        n   : natural range 0 to 1;
        clk : std_logic;
        n0  : out std_logic_vector (3 downto 0);
        n1  : out std_logic_vector (3 downto 0);
        na  : out std_logic_vector (3 downto 0));
end vhdl_proc_inout_array_elem;

architecture behav of vhdl_proc_inout_array_elem is
  procedure neg (v : inout std_logic_vector(3 downto 0)) is
  begin
    v := not v;
  end neg;
begin
  process(clk)
    type t_arr is array (natural range <>) of std_logic_vector(3 downto 0);
    variable mem : t_arr (0 to 1);
  begin
    if rising_edge (clk) then
      mem (n) := a;
      neg (mem (n));
      na <= mem (n);
    end if;
    n0 <= mem (0);
    n1 <= mem (1);
  end process;
end behav;
