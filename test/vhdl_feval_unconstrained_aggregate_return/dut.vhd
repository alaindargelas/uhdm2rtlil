-- A function folded at compile time that returns a positional aggregate of
-- a ONE-dimensional unconstrained array type (#2196, nvc integer2):
-- `return (1, 2, 3)` of `array (integer range <>) of integer` was measured
-- as one element, the fold failed and the call was X.  The constant takes
-- the index range integer'left to integer'left + 2.  TRUE under nvc 1.23.1.
entity vhdl_feval_unconstrained_aggregate_return is
  port ( x : in integer; check_1, check_2, check_3, check_4 : out boolean );
end entity;
architecture a of vhdl_feval_unconstrained_aggregate_return is
  type array_t is array (integer range <>) of integer;
  type nat_array is array (natural range <>) of integer;
  function get_array return array_t is begin return (1, 2, 3); end function;
  function get_nat (b : integer) return nat_array is begin return (b, b + 1, b + 2, b + 3); end function;
begin
  process (x) is
    constant c : array_t := get_array;
    constant n : nat_array := get_nat(10);
  begin
    check_1 <= c'left = integer'left;
    check_2 <= c(integer'left + 1) = 2 and c(integer'left) = 1 and c(integer'left + 2) = 3;
    check_3 <= n'length = 4 and n(0) = 10 and n(3) = 13;
    check_4 <= get_nat(5)(1) = 6;
  end process;
end architecture;
