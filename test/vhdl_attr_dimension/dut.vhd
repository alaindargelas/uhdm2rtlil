-- An array attribute measures the dimension its argument names (#2488):
-- a constrained 2-D type's second range, and an unconstrained 2-D
-- constant's aggregate.  Every condition holds (nvc 1.23.1), so y = a.
entity vhdl_attr_dimension is
  port (a : in  bit_vector(7 downto 0);
        y : out bit_vector(7 downto 0));
end entity;

architecture rtl of vhdl_attr_dimension is
  type int2d is array (natural range <>, natural range <>) of integer;
  constant c : int2d := ((0, 3, 4, 5), (6, 7, 8, 9));
  type t is array (0 to 2, 5 downto 1) of integer;
  signal s : t;
  signal c0, c1, c2, c3, c4, c5, c6, c7 : boolean;
begin
  s <= (others => (others => 0));
  c0 <= c'length(1) = 2;
  c1 <= c'length(2) = 4 and c'length = 2;
  c2 <= c'high(1) = 1 and c'high(2) = 3 and c'low(2) = 0;
  c3 <= s'length(1) = 3 and s'length(2) = 5;
  c4 <= s'left(2) = 5 and s'right(2) = 1 and s'high(2) = 5 and s'low(2) = 1;
  c5 <= s'ascending(1) and not s'ascending(2);

  process (all) is
    variable sum : integer;
  begin
    sum := 0;
    for j in c'range(2) loop
      sum := sum + c(1, j);
    end loop;
    c6 <= sum = 30;
    sum := 0;
    for j in s'reverse_range(2) loop
      sum := sum + j;
    end loop;
    c7 <= sum = 15;
  end process;

  y(0) <= a(0) when c0 else not a(0);
  y(1) <= a(1) when c1 else not a(1);
  y(2) <= a(2) when c2 else not a(2);
  y(3) <= a(3) when c3 else not a(3);
  y(4) <= a(4) when c4 else not a(4);
  y(5) <= a(5) when c5 else not a(5);
  y(6) <= a(6) when c6 else not a(6);
  y(7) <= a(7) when c7 else not a(7);
end architecture;
