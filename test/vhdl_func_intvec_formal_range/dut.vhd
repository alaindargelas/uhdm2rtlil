-- Functions over an unconstrained integer_vector / int_array formal (#2370):
--   * double (x * 3): a result of an unconstrained array type, sized by the formal
--     (it measured one element and read zeros), over a local of x'range;
--   * twice (x * 5): the same over a local of x'subtype (nvc attr15);
--   * sum2: a local of x'range over a DESCENDING actual, written by index;
--   * add1: an actual that is a process VARIABLE with an initial value
--     (it read reversed: a(1) was 5);
--   * an `assert` in the process (it made every variable look written, so
--     a variable read but never written lost its initial value).
entity vhdl_func_intvec_formal_range is
  port (a0, a1, a2 : in integer range 0 to 15;
        k          : in integer range 0 to 7;
        d0, d1, d2 : out integer range 0 to 45;
        t0, t1, t2 : out integer range 0 to 75;
        sd         : out integer range 0 to 255;
        e1, e5     : out integer range 0 to 15);
end entity;
architecture rtl of vhdl_func_intvec_formal_range is
  type int_array is array (integer range <>) of integer;
  function double (x : integer_vector) return integer_vector is
    variable r : integer_vector(x'range);
  begin
    for i in x'range loop
      r(i) := x(i) * 3;
    end loop;
    return r;
  end function;
  function twice (x : integer_vector) return integer_vector is
    variable r : x'subtype;
  begin
    for i in r'range loop
      r(i) := x(i) * 5;
    end loop;
    return r;
  end function;
  function sum2 (x : int_array) return integer is
    variable tmp : int_array(x'range);
    variable sum : integer := 0;
  begin
    for i in x'range loop
      tmp(i) := x(i);
    end loop;
    for i in x'range loop
      sum := sum + tmp(i) * i;
    end loop;
    return sum;
  end function;
  function add1 (x : int_array; y : integer) return int_array is
    variable tmp : int_array(1 to 5);
  begin
    for i in 1 to 5 loop
      tmp(i) := x(i) + y;
    end loop;
    return tmp;
  end function;
  signal s, dd, tt : integer_vector(1 to 3) := (others => 0);
  signal b : int_array(4 downto 2) := (others => 0);
begin
  s <= (a0, a1, a2);
  dd <= double(s);
  tt <= twice(s);
  d0 <= dd(1); d1 <= dd(2); d2 <= dd(3);
  t0 <= tt(1); t1 <= tt(2); t2 <= tt(3);
  b <= (a0, a1, a2);
  sd <= sum2(b);
  process (all) is
    variable v : int_array(1 to 5) := (1, 2, 3, 4, 5);
    variable c : int_array(1 to 5);
  begin
    c := add1(v, k);
    e1 <= c(1);
    e5 <= c(5);
    assert c(3) = 3 + k;
  end process;
end architecture;
