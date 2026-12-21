-- An alias of an unconstrained formal (`alias xa : bit_vector(0 to
-- x'length - 1) is x`) indexed in a loop, in a function also called with
-- a SLICE actual (#2362): for that call x'length folded to the whole
-- signal's length, the alias was taken for a sub-range and skipped, and
-- the read failed ("Could not find wire 'xa'").  An alias renames the
-- whole formal: its length is the actual's.
entity vhdl_alias_formal_slice_actual is
    port ( x : in bit_vector(0 to 2);
           a, b : out bit_vector(3 downto 0) );
end entity;
architecture test of vhdl_alias_formal_slice_actual is
    function spread (x : bit_vector) return bit_vector is
        variable v : bit_vector(3 downto 0);
        alias xa : bit_vector(0 to x'length - 1) is x;
    begin
        for i in v'range loop
            v(i) := xa(i mod x'length);
        end loop;
        return v;
    end function;
begin
    a <= spread(x);
    b <= spread(x(0 to 1));
end architecture;
