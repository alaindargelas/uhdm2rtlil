-- A procedure with a timed wait driving a port (#2249): refused, it was a constant.
package p is procedure pulse(signal s : out bit); end package;
package body p is procedure pulse(signal s : out bit) is begin s <= '1'; wait for 1 ns; s <= '0'; end procedure; end package body;
use work.p.all;
entity vhdl_wait_procedure_port is port (a : in bit; p_out : out bit); end entity;
architecture rtl of vhdl_wait_procedure_port is begin
  process begin pulse(p_out); wait on a; end process;
end architecture;
