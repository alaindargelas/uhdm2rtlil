-- An element select of a process variable of a VHDL array of ONE-BIT
-- elements (an enumeration of two literals) whose range does not start at
-- 0 (#2413): element i is bit i - low, ascending and descending.
entity vhdl_enum_array_elem_select is
  port (p, q : in bit;
        o1, o2, o3, o4 : out boolean);
end entity;

architecture rtl of vhdl_enum_array_elem_select is
  type t is (A, B);
  type tv is array (integer range <>) of t;
begin
  process (all) is
    variable xv : tv(1 to 2);
    variable yv : tv(4 downto 3);
  begin
    if p = '1' then xv := (A, B); else xv := (B, A); end if;
    if q = '1' then yv := (A, B); else yv := (B, A); end if;
    o1 <= xv(1) = A;
    o2 <= xv(2) = A;
    o3 <= yv(4) = A;
    o4 <= yv(3) = B;
  end process;
end architecture;
