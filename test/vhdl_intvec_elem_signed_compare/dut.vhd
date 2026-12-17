-- An integer_vector element compared with a narrow signed integer-range
-- port (#2219): the element select read as unsigned, so the port was
-- zero-extended and s(1) = b was FALSE for b = a = -5.
entity vhdl_intvec_elem_signed_compare is
  port (a, b      : in  integer range -100 to 100;
        e_sig     : out boolean;    -- s(1) = b, s a signal
        e_var     : out boolean;    -- v(1) = b, v a process variable
        lt        : out boolean);   -- s(1) < b
end entity;
architecture x of vhdl_intvec_elem_signed_compare is
  signal s : integer_vector(0 to 2);
begin
  s(0) <= 0;
  s(1) <= a;
  s(2) <= 0;
  e_sig <= s(1) = b;
  lt <= s(1) < b;
  process (a, b) is
    variable v : integer_vector(0 to 2);
  begin
    v(1) := a;
    e_var <= v(1) = b;
  end process;
end architecture;
