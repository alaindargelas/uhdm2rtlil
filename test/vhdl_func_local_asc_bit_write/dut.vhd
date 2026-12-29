-- A function local with an ASCENDING range written by element (NvcRegress
-- func17): `y(1 + x'length / 2) := '1'` on `y : bit_vector(1 to
-- x'length)` sets y's MIDDLE element.  Folded at compile time (a constant
-- actual), the write took the index as a bit number and set the MSB, so
-- f("101") read "101"; nvc 1.23.1 reads "111".  A descending local
-- (`(x'length - 1 downto 0)`) maps index i to bit i.
entity vhdl_func_local_asc_bit_write is
  port (a : in  bit_vector(1 to 3);
        y : out bit_vector(1 to 3);    -- f(a), inlined, xor a(1) in the middle
        z : out bit_vector(1 to 3);    -- a xor f("101") xor f("000")
        w : out bit_vector(3 downto 0)); -- (a(1) & a) xor g("0000")
end entity;
architecture test of vhdl_func_local_asc_bit_write is
    function f (x : bit_vector) return bit_vector is
        variable v : bit_vector(1 to x'length) := x;
    begin
        v(1 + x'length / 2) := '1';
        return v;
    end function;
    function g (x : bit_vector) return bit_vector is
        variable v : bit_vector(x'length - 1 downto 0) := x;
    begin
        v(1) := '1';
        v(x'length - 1) := '1';
        return v;
    end function;
begin
    y <= f(a) xor ('0' & a(1) & '0');
    z <= a xor f("101") xor f("000");
    w <= (a(1) & a) xor g("0000");
end architecture;
