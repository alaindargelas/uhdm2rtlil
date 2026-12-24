-- A VHDL function's local array of vectors keeps its element at the LEFT
-- bound at the low end (#2205).  Its element-of-element selects
-- `r(i)(j)` -- written with loop or constant indices, and read -- must
-- use the same layout: read in the packed order (left at the high end),
-- r(1) was written into, and read from, r(0), and to_dv returned its
-- elements swapped (PoC sortnet's to_dv, #2320).  nvc 1.23.1 returns them
-- in place: every check is TRUE for every di.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_func_array_local_nested_select is
  port (di : in std_logic_vector(5 downto 0);
        check_1, check_2, check_3, check_4 : out boolean);
end entity;
architecture a of vhdl_func_array_local_nested_select is
  subtype T_D is std_logic_vector(2 downto 0);
  type T_DV is array(natural range <>) of T_D;
  -- loop-index element-of-element writes
  function wr_loop(d : std_logic_vector(5 downto 0)) return T_DV is
    variable r : T_DV(1 downto 0);
  begin
    for i in 1 downto 0 loop
      for j in 2 downto 0 loop
        r(i)(j) := d(3*i + j);
      end loop;
    end loop;
    return r;
  end function;
  -- constant-index writes into an ASCENDING local
  function wr_const(d : std_logic_vector(5 downto 0)) return T_DV is
    variable r : T_DV(0 to 1);
  begin
    r(0)(2) := d(5); r(0)(1) := d(4); r(0)(0) := d(3);
    r(1)(2) := d(2); r(1)(1) := d(1); r(1)(0) := d(0);
    return r;
  end function;
  -- whole-element writes, then element-of-element reads
  function rd(d : std_logic_vector(5 downto 0)) return std_logic_vector is
    variable r : T_DV(1 downto 0);
    variable f : std_logic_vector(5 downto 0);
  begin
    for i in 1 downto 0 loop
      r(i) := d(3*i+2 downto 3*i);
    end loop;
    for i in 1 downto 0 loop
      for j in 2 downto 0 loop
        f(3*i+j) := r(i)(j);
      end loop;
    end loop;
    return f;
  end function;
  -- the same reads from an ascending local, constant indices
  function rd_asc(d : std_logic_vector(5 downto 0)) return std_logic_vector is
    variable r : T_DV(0 to 1);
  begin
    r(0) := d(5 downto 3); r(1) := d(2 downto 0);
    return r(0)(2) & r(0)(1) & r(0)(0) & r(1)(2) & r(1)(1) & r(1)(0);
  end function;
  signal v, w : T_DV(1 downto 0);
begin
  v <= wr_loop(di);
  w <= wr_const(di);
  check_1 <= v(1) & v(0) = di;
  check_2 <= w(1) & w(0) = di;
  check_3 <= rd(di) = di;
  check_4 <= rd_asc(di) = di;
end architecture;
