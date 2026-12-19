-- An oscillator read by the design (#2249): refused, it was folded away.
entity vhdl_oscillator_read is port (a : in bit; q2 : out bit); end entity;
architecture rtl of vhdl_oscillator_read is signal ck2 : bit := '0'; begin
  ck2 <= not ck2 after 5 ns; q2 <= ck2;
end architecture;
