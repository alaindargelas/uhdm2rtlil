-- Two instances of an entity with a generic function and no generic type,
-- each binding a different function: one module body cannot hold both
-- (#2323).
entity gsub_f is
  generic (function f (a : bit) return bit);
  port (a : in bit; y : out bit);
end entity;

architecture rtl of gsub_f is
begin
  y <= f(a);
end architecture;

entity vhdl_generic_subprog_two_actuals_refused is
  port (a : in bit; y0, y1 : out bit);
end entity;

architecture rtl of vhdl_generic_subprog_two_actuals_refused is
  function inv (x : bit) return bit is
  begin
    return not x;
  end function;
  function buf (x : bit) return bit is
  begin
    return x;
  end function;
begin
  u0 : entity work.gsub_f generic map (f => inv) port map (a => a, y => y0);
  u1 : entity work.gsub_f generic map (f => buf) port map (a => a, y => y1);
end architecture;
