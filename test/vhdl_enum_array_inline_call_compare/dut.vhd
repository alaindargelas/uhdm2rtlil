-- #2413: element selects of a tv(1 to 2) variable of a 1-bit enum array, and an inlined user "and" on it compared with an aggregate.
entity vhdl_enum_array_inline_call_compare is
  port (sel : in bit; o1, o2, o3, o4, o5, o6 : out boolean);
end entity;
architecture test of vhdl_enum_array_inline_call_compare is
    type t is (A, B);
    type tv is array (integer range <>) of t;
    function "and"(x, y : t) return t is
    begin
        if x = y then return A; else return B; end if;
    end function;
    function "and"(x, y : tv) return tv is
        variable tmp : tv(x'range);
    begin
        for i in x'range loop
            tmp(i) := x(i) and y(i);
        end loop;
        return tmp;
    end function;
begin
    process (all) is
        variable xv, yv, zv : tv(1 to 2);
    begin
        if sel = '1' then xv := (A, B); else xv := (B, B); end if;
        yv := (B, B);
        zv := xv and yv;
        o1 <= xv(1) = A;
        o2 <= zv(1) = B;
        o3 <= zv(2) = A;
        o4 <= zv = (B, A);
        o5 <= (xv and yv) = (B, A);
        o6 <= xv = (A, B);
    end process;
end architecture;
