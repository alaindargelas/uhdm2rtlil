-- An element of a STRING element of a record (#2311): r.b(3) with
-- b : string(1 to 4) is the third CHARACTER, eight bits, not bit 3.
package vhdl_record_string_elem_pkg is
  type rec_t is record
    a : bit;
    b : string(1 to 4);
  end record;
  type urec_t is record
    k : bit;
    s : string;
  end record;
end package;

use work.vhdl_record_string_elem_pkg.all;
entity vhdl_record_string_elem_sub is
  port ( pr : in rec_t; first : out natural );
end entity;
architecture a of vhdl_record_string_elem_sub is
begin
  first <= character'pos(pr.b(1));
end architecture;

use work.vhdl_record_string_elem_pkg.all;
entity vhdl_record_string_elem_select is
  port ( c0, c1, c2, c3 : in natural range 0 to 255;
         i  : in natural range 0 to 3;
         a  : in bit;
         y3, yi, yf, yu : out natural range 0 to 255;
         yw : out natural range 0 to 511;
         ya, yk : out bit );
end entity;
architecture test of vhdl_record_string_elem_select is
  signal r : rec_t;
  signal u : urec_t(s(1 to 3));
  signal w : rec_t;
  signal f : natural;
begin
  r <= (a, character'val(c0) & character'val(c1) & character'val(c2) & character'val(c3));
  u <= (not a, character'val(c3) & character'val(c1) & character'val(c0));
  process (all) begin
    w <= (a, "ABCD");
    w.b(2) <= character'val(c3);
  end process;
  y3 <= character'pos(r.b(3));
  yi <= character'pos(r.b(i + 1));
  yu <= character'pos(u.s(2));
  yw <= character'pos(w.b(2)) + character'pos(w.b(3));
  ya <= r.a;
  yk <= u.k;
  sub: entity work.vhdl_record_string_elem_sub port map (pr => r, first => f);
  yf <= f;
end architecture;
