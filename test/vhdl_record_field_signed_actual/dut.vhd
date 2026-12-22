-- scale1(c.val) with c.val = -5 computed 3 * 251: the field, a slice of the
-- record's wire, was zero-extended to the INTEGER formal (#2356,
-- Vhdl2019Cob lrm_empty_record).
package p2 is
    type rec_t is record
        tag  : natural range 0 to 15;
        val  : integer range -127 to 127;
    end record;
    function scale1 (v : integer) return integer;
end package;
package body p2 is
    function scale1 (v : integer) return integer is
    begin
        return 3 * v;
    end function;
end package body;
use work.p2.all;
entity top2 is
    port ( v : in integer range -127 to 127;
           o : out integer;
           check_1, check_2 : out boolean );
end entity;
architecture a of top2 is
    signal c : rec_t;
    signal s : integer range -127 to 127;
begin
    c.val <= v;
    c.tag <= 0;
    s <= v;
    o <= scale1(c.val);
    check_1 <= scale1(s) = 3 * v;
    check_2 <= scale1(c.val) = 3 * v;
end architecture;
