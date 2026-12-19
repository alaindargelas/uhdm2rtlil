-- Test-bench processes with timed waits that nothing synthesizable reads (#2249): still read; the design is z <= not a.
entity vhdl_timed_wait_unread is port (a : in bit; z : out bit); end entity;
architecture rtl of vhdl_timed_wait_unread is signal tbmsg, tbonly : bit := '0'; begin
  z <= not a;
  tb : process begin tbmsg <= '1'; wait for 10 ns; tbmsg <= '0'; wait; end process;
  mon : process begin tbonly <= tbmsg; wait for 1 ns; end process;
end architecture;
