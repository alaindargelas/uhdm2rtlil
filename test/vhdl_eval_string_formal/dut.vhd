-- A function called with a string or bit-string LITERAL is evaluated at
-- compile time (#2278).  Three defects there: an unconstrained STRING formal
-- measured one character (`str'length` = 1); `for i in s'range` steps by
-- `s'ascending ? 1 : -1` and 'ascending was unknown, so an ascending range
-- was walked once, downwards; and a `return` inside the loop did not end
-- the call, so the trailing `return false` overwrote the result.
entity vhdl_eval_string_formal is
  port ( a : in bit_vector(3 downto 0); y : out bit_vector(3 downto 0) );
end entity;
architecture test of vhdl_eval_string_formal is
    function contains (str : string; find : character) return boolean is
    begin
        for i in str'range loop
            if str(i) = find then return true; end if;
        end loop;
        return false;
    end function;
    function len (str : string) return integer is
    begin
        return str'length;
    end function;
    function containsb (str : bit_vector; find : bit) return boolean is
    begin
        for i in str'range loop
            if str(i) = find then return true; end if;
        end loop;
        return false;
    end function;
begin
  y(0) <= a(0) when contains("5.0", '.') else not a(0);
  y(1) <= a(1) when len("5.0") = 3 else not a(1);
  y(2) <= a(2) when containsb("010", '1') else not a(2);
  y(3) <= not a(3) when contains("abc", 'x') else a(3);
end architecture;
