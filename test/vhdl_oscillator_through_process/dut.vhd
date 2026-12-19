-- An oscillator closed through a PROCESS (#2249): `a <= not b after 5 ns`
-- with `b <= a` in a process.  q read a silent constant.  Refused.
entity vhdl_oscillator_through_process is port (x : in bit; q : out bit); end entity;
architecture rtl of vhdl_oscillator_through_process is signal a, b : bit := '0'; begin
  a <= not b after 5 ns;
  process (a) begin b <= a; end process;
  q <= a and x;
end architecture;
