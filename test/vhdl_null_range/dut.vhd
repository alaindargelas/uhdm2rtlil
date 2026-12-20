-- VHDL null ranges (#2307): an ascending range with left > right or a
-- descending one with left < right has no elements.  Objects of such a
-- type are 0 bits wide and vanish from a concatenation; a subprogram sees
-- 'length 0 for a null actual or a local whose range is null.
entity vhdl_null_range_sub is
  port (a : in bit_vector(3 downto 0); z : in bit_vector(7 to 4);
        y : out bit_vector(3 downto 0));
end;
architecture x of vhdl_null_range_sub is
begin
  y <= z & a;
end;
entity vhdl_null_range is
  port (a : in bit_vector(3 downto 0);
        y1, y2, y3, y4 : out bit_vector(3 downto 0);
        l1, l2, l3, l4, c1 : out integer range 0 to 31;
        r1, r2, r3, r4 : out bit_vector(3 downto 0);
        m1, m2, m3, m4 : out integer range 0 to 31);
end;
architecture x of vhdl_null_range is
  signal n : bit_vector(40 to 25);
  signal d : bit_vector(2 downto 5);
  constant cn : bit_vector(5 to 2) := (others => '1');
  signal e : bit_vector(7 to 4);
  -- c'range / c'reverse_range: the prefix's direction decides null-ness.
  constant cu : bit_vector(40 to 25) := (others => '0');
  constant cd : bit_vector(2 downto 5) := (others => '0');
  constant cv : bit_vector(0 to 2) := "101";
  signal su : bit_vector(cu'range);
  signal sd : bit_vector(cd'range);
  signal sv : bit_vector(cv'range);
  signal sr : bit_vector(cu'reverse_range);
  function len(v : bit_vector) return integer is
  begin
    return v'length;
  end function;
  function cntf(v : bit_vector) return integer is
    variable c : integer := 0;
  begin
    for i in v'range loop c := c + 1; end loop;
    return c;
  end function;
  function loclen(k : integer) return integer is
    variable w : bit_vector(k to 3);
  begin
    return w'length;
  end function;
begin
  y1 <= a & n;
  y2 <= d & a;
  y3 <= cn & a;
  u : entity work.vhdl_null_range_sub port map (a => a, z => e, y => y4);
  l1 <= len(n);
  l2 <= len(a);
  l3 <= loclen(9);
  l4 <= loclen(2);
  c1 <= cntf(n);
  sv <= "110";
  r1 <= su & a;
  r2 <= sd & a;
  r3 <= sv & a(0);
  r4 <= sr & a;
  m1 <= su'length; m2 <= sd'length; m3 <= sv'length; m4 <= sr'length;
end;
