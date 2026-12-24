-- #2196 (nvc cond2 check_3): a NULL slice actual `k(3 downto 4)` of a
-- descending k, bound to an unconstrained formal, is a null range: its
-- 'length is 0 and a loop over its 'range runs no time, in a procedure
-- and in a function.  Its bounds read as an ascending range of two.
entity vhdl_null_slice_formal is
  port (k : in bit_vector(3 downto 0); check_1, check_2, check_3, check_4 : out boolean);
end;
architecture a of vhdl_null_slice_formal is
  procedure first_bit (x : bit_vector; variable idx : out integer) is
  begin
    idx := -1;
    for i in x'range loop
      idx := i;
      return;
    end loop;
  end procedure;
  function len (x : bit_vector) return integer is begin return x'length; end function;
  function cnt (x : bit_vector) return integer is
    variable n : integer := 0;
  begin
    for i in x'range loop n := n + 1; end loop;
    return n;
  end function;
begin
  process (k) is
    variable fb : integer;
  begin
    first_bit(k(3 downto 4), fb);
    check_1 <= fb = -1;
    check_2 <= len(k(3 downto 4)) = 0;
    check_3 <= cnt(k(3 downto 4)) = 0;
    first_bit(k(2 downto 1), fb);
    check_4 <= fb = 2;
  end process;
end;
