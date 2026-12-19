-- An oscillator through TWO signals (#2249): no single assignment reads its
-- own target, and q read a silent constant.  Refused.
entity vhdl_oscillator_two_signals is port (x : in bit; q : out bit); end entity;
architecture rtl of vhdl_oscillator_two_signals is signal a, b : bit := '0'; begin
  a <= not b after 5 ns;
  b <= a;
  q <= a and x;
end architecture;
