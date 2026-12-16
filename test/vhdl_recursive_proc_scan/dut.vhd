-- A RECURSIVE procedure called from a clocked process that only the edge
-- cofactoring could lower.  vhdl_written_objects descended into the callee's
-- body to find what it writes, re-entered it at the recursive call, and
-- overflowed the stack (SIGSEGV; VUnit testbenches GhdlGna issue2654 /
-- issue2727, VhdlCompliance tb_read_out_port, ...).  The scan now stops at a
-- procedure it is already inside, and the process is refused with the #2027
-- error, as any process the reader cannot lower is.
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_recursive_proc_scan is
  port (clk, rst : in std_logic; a : in std_logic_vector(3 downto 0);
        q : out std_logic_vector(3 downto 0); p : out std_logic);
end entity;
architecture rtl of vhdl_recursive_proc_scan is
  procedure count(variable n : inout natural) is
  begin
    if n > 0 then n := n - 1; count(n); end if;
  end procedure;
begin
  process (clk, rst)
    variable k : natural;
  begin
    k := 3; count(k);
    if rst = '1' then q <= (others => '0');
    elsif rising_edge(clk) then q <= a; end if;
    p <= a(0);
  end process;
end architecture;
