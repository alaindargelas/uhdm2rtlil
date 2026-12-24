-- A nested function reads a FORMAL of its enclosing function up-level
-- (nvc lower/nest1).  In the process the name is also a process variable
-- holding another value: the formal must win.
entity vhdl_nested_fn_uplevel_formal is
  port (a  : in  integer range -1000 to 1000;
        b  : in  integer range -1000 to 1000;
        o1 : out integer;
        o2 : out integer;
        o3 : out integer);
end entity;

architecture rtl of vhdl_nested_fn_uplevel_formal is
  function twice_plus(y : integer; k : integer) return integer is
    function inner return integer is
    begin
      return 2 * y + k;
    end function;
  begin
    return inner;
  end function;
begin
  o3 <= twice_plus(a, b);
  process (all)
    variable y : integer;
    impure function add_to(y : integer) return integer is
      impure function do_it return integer is
      begin
        return b + y;
      end function;
    begin
      return do_it;
    end function;
  begin
    y := a - 7;
    o1 <= add_to(a);
    o2 <= y;
  end process;
end architecture;
