-- An array local whose element type is sized by the call's formals
-- (`array (natural range <>) of bit_vector(dataw - 1 downto 0)`, nvc
-- issue94): the local is laid out one bit per element, so an aggregate
-- written into an element cannot be held.  Refused (#2420) until the
-- result width is right (#2423).
entity vhdl_eval_elem_width_refused is
  port (o : out bit_vector(5 downto 0));
end;

architecture rtl of vhdl_eval_elem_width_refused is
  function func (dataw : integer; shiftw : integer) return bit_vector is
    type bva is array (natural range <>) of bit_vector(dataw - 1 downto 0);
    variable y : bva(0 to shiftw);
  begin
    y(0) := (others => '1');
    y(1) := (others => '0');
    return y(0);
  end function;
begin
  o <= func(6, 4);
end;
