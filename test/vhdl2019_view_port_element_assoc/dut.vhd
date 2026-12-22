-- A mode-view record port associated element by element with plain
-- signals (`p.req => e, p.data => a, ...`, #2397).  Surelog hands the
-- actual over as one concatenation of the element actuals; each must land
-- in its own field, `in` elements driving it and `out` elements reading
-- it.  u2 writes the associations out of member order.
package vpa_pkg is
    type req_t is record
        req  : boolean;
        data : integer range 0 to 255;
        ack  : boolean;
        res  : integer range 0 to 511;
    end record;
    view req_v of req_t is
        req, data : in;
        ack, res : out;
    end view;
end package;

use work.vpa_pkg.all;
entity vpa_core is
    port ( p : view req_v );
end entity;
architecture rtl of vpa_core is
begin
    p.ack <= not p.req;
    p.res <= p.data * 2 when p.req else p.data + 3;
end architecture;

use work.vpa_pkg.all;
entity vhdl2019_view_port_element_assoc is
    port ( a, b : in integer range 0 to 255;
           e, f : in boolean;
           k1, k2 : out boolean;
           o1, o2 : out integer range 0 to 511 );
end entity;
architecture rtl of vhdl2019_view_port_element_assoc is
begin
    u1 : entity work.vpa_core
        port map (p.req => e, p.data => a, p.ack => k1, p.res => o1);
    u2 : entity work.vpa_core
        port map (p.res => o2, p.ack => k2, p.data => b, p.req => f);
end architecture;
