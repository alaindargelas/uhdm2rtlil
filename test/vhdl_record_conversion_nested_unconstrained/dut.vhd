-- LRM 9.3.6: a conversion between closely related records matches the
-- elements by NAME, a nested record element too (it was copied by
-- position), and an UNCONSTRAINED target element takes the operand's
-- (u2(q1) failed).  q2.v(1) also read q2 at the end of the process, not
-- after the conversion (#2357, Vhdl2019Cob nvc conv9).
entity top is
    port ( a, b : in integer range -100 to 100;
           o1, o2 : out integer;
           check_1, check_2, check_3 : out boolean );
end entity;
architecture test of top is
    type t1 is record x, y : integer; end record;
    type t2 is record y, x : integer; end record;
    type n1 is record n : t1; z : integer; end record;
    type n2 is record z : integer; n : t2; end record;
    type u1 is record v : integer_vector(1 to 2); z : integer; end record;
    type u2 is record z : integer; v : integer_vector; end record;
begin
    process (a, b) is
        variable p1 : n1;
        variable p2 : n2;
        variable q1 : u1;
        variable q2 : u2(v(1 to 2));
    begin
        p1 := (n => (x => a, y => b), z => 7);
        p2 := n2(p1);
        o1 <= p2.n.x;
        check_1 <= p2.n.x = a and p2.n.y = b and p2.z = 7;
        q1 := (v => (a, b), z => 3);
        q2 := u2(q1);
        o2 <= q2.v(2);
        check_2 <= q2.v(1) = a and q2.v(2) = b and q2.z = 3;
        q2 := (z => 4, v => (b, a));
        q1 := u1(q2);
        check_3 <= q1.v(1) = b and q1.v(2) = a and q1.z = 4;
    end process;
end architecture;
