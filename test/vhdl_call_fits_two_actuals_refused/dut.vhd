-- A call of 'f' with two actuals against the single f(x : real): it fits no
-- overload (nvc rejects it).  Surelog binds it to f by name, and read_uhdm
-- inlined f with its formal missing or extra; now the binding is checked
-- against the formals and the call is refused as unbound (#2323).
entity vhdl_call_fits_two_actuals_refused is
  port (y : out bit);
end entity;
architecture rtl of vhdl_call_fits_two_actuals_refused is
  function f (x : real) return bit is
  begin
    if x > 0.5 then return '1'; else return '0'; end if;
  end function;
begin
  y <= f(1.0, 2.0);
end architecture;
