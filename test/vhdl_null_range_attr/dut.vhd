-- 'length, 'range and slices of VHDL null arrays (#2307): Surelog folds
-- the attributes of a module-level object honouring to / downto (Surelog
-- #4730); the reader takes a slice's direction from its prefix, since a
-- part_select carries none.  Non-null slices are the controls.
entity vhdl_null_range_attr is
  port (a : in bit_vector(3 downto 0); x : in bit_vector(0 to 7);
        o_len : out boolean;
        cnt : out integer range 0 to 31;
        y1, y2 : out bit_vector(3 downto 0);
        s1, s2, s3, s4 : out integer range 0 to 31);
end;
architecture x of vhdl_null_range_attr is
  signal n : bit_vector(40 to 25);
  constant cn : integer_vector(5 to 2) := (others => 7);
begin
  o_len <= n'length = 0 and cn'length = 0;
  y1 <= x(5 to 2) & a;
  y2 <= a(1 downto 3) & a;
  s1 <= x(5 to 2)'length;
  s2 <= a(1 downto 3)'length;
  s3 <= x(2 to 5)'length;
  s4 <= a(3 downto 1)'length;
  process (a)
    variable c : integer range 0 to 31;
  begin
    c := 0;
    for i in n'range loop c := c + 1; end loop;
    cnt <= c;
  end process;
end;
