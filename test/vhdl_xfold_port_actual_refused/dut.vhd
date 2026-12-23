-- A port ACTUAL that is a call folded at compile time to X (#2305): the
-- child instance reads it, and its output with it.  Refused.
-- nvc 1.23.1: f(-3) = 2, so o = i + 2.
entity xfold_pa_child is
  port ( x : in integer; i : in integer range 0 to 7; o : out integer );
end entity;
architecture a of xfold_pa_child is
begin
  o <= x + i;
end architecture;

entity vhdl_xfold_port_actual_refused is
  port ( i : in integer range 0 to 7; o : out integer );
end entity;
architecture a of vhdl_xfold_port_actual_refused is
  function f (n : integer) return integer is
  begin
    return bit'pos('1' ?= bit'val(n mod 2)) + 1;
  end function;
begin
  u : entity work.xfold_pa_child port map (x => f(-3), i => i, o => o);
end architecture;
