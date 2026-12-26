-- Function-local constant TABLES in a function evaluated at compile time
-- (#2425): a 2-D table indexed by an enumeration and a bit (GhdlGna
-- func_test3 mod5), a 2-D integer table with a descending range and
-- `others`, and a table indexed by bit (NvcUnit constarr bit_to_char).
entity vhdl_func_const_table_2d is
  port (a, b : in  bit_vector(3 downto 0);
        v    : in  bit_vector(3 downto 0);
        y1   : out bit_vector(3 downto 0);
        y2   : out bit_vector(3 downto 0);
        z    : out bit_vector(4 downto 0);
        k    : out bit_vector(3 downto 0));
end entity;

architecture rtl of vhdl_func_const_table_2d is
  constant NBITS : natural := 6;
  type remains is (r0, r1, r2, r3, r4);

  -- true when the dividend is a multiple of 5
  function mod5 (dividend : bit_vector) return boolean is
    type branch is array (remains, bit) of remains;
    constant br_table : branch := (r0 => ('0' => r0, '1' => r1),
                                   r1 => ('0' => r2, '1' => r3),
                                   r2 => ('0' => r4, '1' => r0),
                                   r3 => ('0' => r1, '1' => r2),
                                   r4 => ('0' => r3, '1' => r4));
    variable remaind : remains := r0;
    variable tbit    : bit_vector(NBITS - 1 downto 0) := dividend;
  begin
    for i in dividend'length - 1 downto 0 loop
      remaind := br_table(remaind, tbit(i));
    end loop;
    return remaind = r0;
  end function;

  -- tb(2, 0) = 1, tb(2, 1) = 2, tb(1, 0) = 3, tb(1, 1) = 0, tb(0, *) = 3
  function pick (i, j : integer) return integer is
    type t is array (2 downto 0, 0 to 1) of integer;
    constant tb : t := ((1, 2), (3, 0), others => (others => 3));
  begin
    return tb(i, j);
  end function;

  function bit_to_char (x : bit) return character is
    type table_t is array (bit) of character;
    constant table : table_t := ('0' => '0', '1' => '1');
  begin
    return table(x);
  end function;
begin
  y1 <= a when mod5("101000") else b;   -- 40: a
  y2 <= a when mod5("101001") else b;   -- 41: b
  z(0) <= v(pick(2, 0));                -- v(1)
  z(1) <= v(pick(2, 1));                -- v(2)
  z(2) <= v(pick(1, 0));                -- v(3)
  z(3) <= v(pick(1, 1));                -- v(0)
  z(4) <= v(pick(0, 1));                -- v(3)
  k <= v when bit_to_char('1') = '1' and bit_to_char('0') = '0' else b;
end architecture;
