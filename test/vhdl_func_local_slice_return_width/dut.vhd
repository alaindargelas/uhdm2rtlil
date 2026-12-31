-- A function returning a SLICE of a function-local variable (`variable v :
-- bit_vector(i'length-1 downto 0); return v(l-1 downto 0)`) returns l
-- elements.  read_uhdm sized the result by the argument (8 bits for
-- X"1F"), so the package deferred constant c := f(X"1F", 5) had 'length 8
-- and, compared by element, c = "11111" was FALSE (#2571, NvcRegress
-- issue57).  nvc 1.23.1: len_c = len_d = 5, eq_c = eq_d = TRUE.
package pk is
    constant c : bit_vector;
    function f (i : bit_vector; l : integer range 1 to integer'high) return bit_vector;
end package pk;
package body pk is
    function f (i : bit_vector; l : integer range 1 to integer'high) return bit_vector is
        variable v : bit_vector(i'length-1 downto 0);
    begin
        v := i;
        return v(l-1 downto 0);
    end function f;
    constant c : bit_vector := f(X"1F", 5);
end package body pk;
use work.pk.all;
entity vhdl_func_local_slice_return_width is
  port (len_c, len_d : out integer; eq_c, eq_d : out boolean);
end entity;
architecture a of vhdl_func_local_slice_return_width is
  constant d : bit_vector := f(X"1F", 5);
begin
  len_c <= c'length; len_d <= d'length;
  eq_c <= c = "11111"; eq_d <= d = "11111";
end architecture;
