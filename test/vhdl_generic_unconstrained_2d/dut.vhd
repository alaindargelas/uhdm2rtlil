-- A generic of an unconstrained 2-D array type mapped from a function
-- result (#2171): its shape comes from the value.  The function returns
-- an aggregate (get_vec) or a constrained local filled in a loop (get_loop).
package vhdl_generic_unconstrained_2d_pkg is
  type int_vec_2d is array (natural range <>, natural range <>) of integer;
end package;
use work.vhdl_generic_unconstrained_2d_pkg.all;
entity vhdl_generic_unconstrained_2d_sub is
  generic (G : int_vec_2d; H : int_vec_2d);
  port (ok : out boolean);
end entity;
architecture a of vhdl_generic_unconstrained_2d_sub is
begin
  ok <= G(0, 0) = 1 and G(0, 2) = 3 and G(1, 0) = 4 and G(1, 2) = 6 and
        H(0, 0) = 10 and H(0, 1) = 11 and H(2, 0) = 30 and H(2, 1) = 31;
end architecture;
use work.vhdl_generic_unconstrained_2d_pkg.all;
entity vhdl_generic_unconstrained_2d is
  port (ok : out boolean);
end entity;
architecture a of vhdl_generic_unconstrained_2d is
  function get_vec return int_vec_2d is
  begin
    return ((1, 2, 3), (4, 5, 6));
  end function;
  function get_loop return int_vec_2d is
    variable r : int_vec_2d(0 to 2, 0 to 1);
  begin
    for i in 0 to 2 loop
      for j in 0 to 1 loop
        r(i, j) := (i + 1) * 10 + j;
      end loop;
    end loop;
    return r;
  end function;
begin
  u : entity work.vhdl_generic_unconstrained_2d_sub
    generic map (G => get_vec, H => get_loop) port map (ok => ok);
end architecture;
