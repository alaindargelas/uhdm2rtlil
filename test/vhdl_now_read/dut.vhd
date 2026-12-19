-- VHDL `now` read by a port (#2249): refused, it was a constant.
entity vhdl_now_read is port (a : in bit; late : out boolean); end entity;
architecture rtl of vhdl_now_read is begin
  process (a) begin late <= now > 10 ns; end process;
end architecture;
