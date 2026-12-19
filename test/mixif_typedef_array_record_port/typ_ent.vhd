-- The VHDL side of mixif_typedef_array_record_port (#2197).
package typ_pkg is
  type pair_t is record
    lo, hi : natural range 0 to 255;
  end record;
  type pair_arr is array (0 to 1) of pair_t;
end package;

use work.typ_pkg.all;
entity typ_ent is
  port (en  : in  boolean;
        n   : in  natural range 0 to 255;
        p   : in  positive range 1 to 255;
        prs : out pair_arr);
end entity;
architecture rtl of typ_ent is
begin
  prs(0) <= (lo => n, hi => p);
  prs(1) <= (lo => p, hi => n) when en else (lo => 0, hi => 0);
end architecture;
