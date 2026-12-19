-- A record port with an unconstrained element (`b : bit_vector`),
-- constrained by the actual's subtype `rec_t(b(1 to 3))` (#2179).  A
-- second instance with a 5-bit element takes its own module.
package vhdl_rec_port_unconstrained_elem_pkg is
    type rec_t is record
        x : bit;
        b : bit_vector;
    end record;
end package;
use work.vhdl_rec_port_unconstrained_elem_pkg.all;
entity vhdl_rec_port_unconstrained_elem_sub is
    port ( i : in rec_t; o : out rec_t );
end entity;
architecture test of vhdl_rec_port_unconstrained_elem_sub is
begin
    o.x <= not i.x;
    o.b <= not i.b;
end architecture;
use work.vhdl_rec_port_unconstrained_elem_pkg.all;
entity vhdl_rec_port_unconstrained_elem is
    port ( ix : in bit; ib : in bit_vector(1 to 3); ic : in bit_vector(4 downto 0);
           ox : out bit; ob : out bit_vector(1 to 3); oc : out bit_vector(4 downto 0);
           check_1 : out boolean );
end entity;
architecture test of vhdl_rec_port_unconstrained_elem is
    signal i, o : rec_t(b(1 to 3));
    signal j, p : rec_t(b(4 downto 0));
begin
    i.x <= ix; i.b <= ib;
    j.x <= ix; j.b <= ic;
    u: entity work.vhdl_rec_port_unconstrained_elem_sub port map (i, o);
    v: entity work.vhdl_rec_port_unconstrained_elem_sub port map (j, p);
    ox <= o.x; ob <= o.b; oc <= p.b;
    check_1 <= o.b = not ib and o.x = not ix and p.b = not ic and p.x = not ix;
end architecture;
