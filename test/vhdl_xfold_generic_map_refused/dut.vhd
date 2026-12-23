-- A GENERIC MAP actual that is a call folded at compile time to X (#2305).
-- It added no value to the instance's $paramod signature, so the instance
-- became the DEFAULT definition and read g = 0.  Refused: the child reads g.
-- nvc 1.23.1: f(-3) = 2, so o = i + 2.
entity xfold_gm_child is
  generic ( g : integer := 0 );
  port ( i : in integer range 0 to 7; o : out integer );
end entity;
architecture a of xfold_gm_child is
begin
  o <= g + i;
end architecture;

entity vhdl_xfold_generic_map_refused is
  port ( i : in integer range 0 to 7; o : out integer );
end entity;
architecture a of vhdl_xfold_generic_map_refused is
  function f (n : integer) return integer is
  begin
    return bit'pos('1' ?= bit'val(n mod 2)) + 1;
  end function;
begin
  u : entity work.xfold_gm_child generic map (g => f(-3)) port map (i => i, o => o);
end architecture;
