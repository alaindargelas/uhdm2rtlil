-- (a'range'value, b'range'value): each element is typed a'range'record,
-- whose left / right are of subtype a.  Packed at that type and not at the
-- array's element type (integer'range'record), set(0).left read 0 (#2341,
-- Vhdl2019Cob nvc range4).
entity dut is
    port ( x : in integer range 0 to 1000;
           l0, r1 : out integer;
           check_1, check_2, check_3 : out boolean ) ;
end entity ;
architecture arch of dut is
    type ranges_t is array(natural range <>) of integer'range'record ;
    subtype a is integer range 100 to 200 ;
    subtype b is integer range 300 to 400 ;
    constant set : ranges_t := (a'range'value, b'range'value) ;
    constant set2 : ranges_t := (
        (left => 100, right => 200, direction => ascending),
        (left => 300, right => 400, direction => ascending)) ;
    function in_range(x : in integer ; set : ranges_t) return boolean is
    begin
        for idx in set'range loop
            if x >= set(idx).left and x <= set(idx).right then
                return true ;
            end if ;
        end loop ;
        return false ;
    end function ;
    signal s : ranges_t(0 to 1) ;
begin
    s <= set ;
    l0 <= s(0).left ;
    r1 <= s(1).right ;
    check_1 <= set = set2;
    check_2 <= x > 1000 or in_range(x, set) = ((x >= 100 and x <= 200) or (x >= 300 and x <= 400));
    check_3 <= x > 1000 or in_range(x, set2) = ((x >= 100 and x <= 200) or (x >= 300 and x <= 400));
end architecture ;
