-- q(i).field on an array-of-records SIGNAL parameter of a procedure,
-- written and read element by element (#2398).  serve_all takes the
-- array as a VHDL-2019 mode view, as does flip_all; the actuals
-- have an ascending range not starting at 0 and a descending range, so
-- the element order inside the formal is checked too.
package vpp_pkg is
    type req_t is record
        op  : integer range 0 to 255;
        neg : boolean;
        res : integer range 0 to 127;
        ok  : boolean;
    end record;
    type req_arr is array (natural range <>) of req_t;
    view req_v of req_t is
        op, neg : in;
        res, ok : out;
    end view;
    procedure serve_all (signal q : view (req_v) of req_arr);
    procedure flip_all (signal q : view (req_v) of req_arr);
end package;
package body vpp_pkg is
    procedure serve_all (signal q : view (req_v) of req_arr) is
    begin
        for i in q'range loop
            q(i).res <= q(i).op / 2;
            q(i).ok <= q(i).neg;
        end loop;
    end procedure;
    procedure flip_all (signal q : view (req_v) of req_arr) is
    begin
        for i in q'range loop
            q(i).res <= (q(i).op + i) mod 128;
            q(i).ok <= not q(i).neg;
        end loop;
    end procedure;
end package body;

use work.vpp_pkg.all;
entity vhdl2019_view_proc_array_field is
    port ( a : in integer range 0 to 255;
           n : in bit_vector(0 to 2);
           r1, r2, r3 : out integer range 0 to 127;
           f2, f1, f0 : out integer range 0 to 127;
           k : out bit_vector(0 to 5) );
end entity;
architecture rtl of vhdl2019_view_proc_array_field is
    signal rb : req_arr(1 to 3);
    signal rc : req_arr(4 downto 2);
    function b2b (b : boolean) return bit is
    begin
        if b then return '1'; else return '0'; end if;
    end function;
begin
    g : for i in 1 to 3 generate
        rb(i).op <= (a + i * 50) mod 256;
        rb(i).neg <= n(i - 1) = '1';
        rc(i + 1).op <= (a + i * 30) mod 256;
        rc(i + 1).neg <= n(3 - i) = '1';
    end generate;
    serve_all(rb);
    flip_all(rc);
    r1 <= rb(1).res;  r2 <= rb(2).res;  r3 <= rb(3).res;
    f2 <= rc(4).res;  f1 <= rc(3).res;  f0 <= rc(2).res;
    k <= b2b(rb(1).ok) & b2b(rb(2).ok) & b2b(rb(3).ok) &
         b2b(rc(4).ok) & b2b(rc(3).ok) & b2b(rc(2).ok);
end architecture;
