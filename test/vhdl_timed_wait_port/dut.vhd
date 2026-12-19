-- A 'wait for' clock generator driving a port (#2249): refused, it was a constant.
entity vhdl_timed_wait_port is port (a : in bit; clk_out : out bit); end entity;
architecture rtl of vhdl_timed_wait_port is begin
  process begin clk_out <= '0'; wait for 5 ns; clk_out <= '1'; wait for 5 ns; end process;
end architecture;
