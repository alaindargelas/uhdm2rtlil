-- A VHDL function local with no initializer starts at T'left of its type
-- (LRM 14.4.2.1): a bit_vector all '0', a boolean false, an integer range
-- its left bound, every element of a 2-D array of vectors '0'.  Both
-- inliners are exercised: a body with a loop and a straight-line body.
package p is
  type m_t is array (0 to 1, 0 to 1) of bit_vector(3 downto 0);
  function keep_col(a : m_t; constant k : natural range 0 to 1) return m_t;
  function keep_bit(x : bit_vector(3 downto 0); n : natural range 0 to 3) return bit_vector;
  function flip(x : bit_vector(3 downto 0)) return boolean;
  function from_left(x : bit_vector(3 downto 0)) return natural;
  function plain(a : m_t) return m_t;
end package;

package body p is
  -- loop body: only column k is copied, the rest keeps the default
  function keep_col(a : m_t; constant k : natural range 0 to 1) return m_t is
    variable r : a'subtype;
  begin
    for i in r'range(1) loop
      for j in r'range(2) loop
        if j = k then r(i, j) := a(i, j); end if;
      end loop;
    end loop;
    return r;
  end function;

  function keep_bit(x : bit_vector(3 downto 0); n : natural range 0 to 3) return bit_vector is
    variable r : bit_vector(3 downto 0);
  begin
    r(n) := x(n);
    return r;
  end function;

  function flip(x : bit_vector(3 downto 0)) return boolean is
    variable b : boolean;
  begin
    for i in x'range loop
      if x(i) = '1' then b := not b; end if;
    end loop;
    return b;
  end function;

  function from_left(x : bit_vector(3 downto 0)) return natural is
    variable c : integer range 3 to 30;
  begin
    if x(3) = '1' then c := c + 8; end if;
    return c;
  end function;

  -- straight-line body: one element written
  function plain(a : m_t) return m_t is
    variable r : a'subtype;
  begin
    r(1, 0) := a(1, 0);
    return r;
  end function;
end package body;

use work.p.all;
entity vhdl_func_local_default is
  port (x : in bit_vector(15 downto 0);
        k : in bit;
        n : in bit_vector(1 downto 0);
        y_col : out bit_vector(15 downto 0);
        y_bit : out bit_vector(3 downto 0);
        y_par : out boolean;
        y_lft : out bit_vector(4 downto 0);
        y_pln : out bit_vector(15 downto 0));
end entity;

architecture a of vhdl_func_local_default is
  function to_nat(b : bit_vector) return natural is
    variable r : natural := 0;
  begin
    for i in b'range loop
      r := r * 2;
      if b(i) = '1' then r := r + 1; end if;
    end loop;
    return r;
  end function;
  function to_bv5(v : natural) return bit_vector is
    variable r : bit_vector(4 downto 0) := "00000";
    variable t : natural := v;
  begin
    for i in 0 to 4 loop
      if t mod 2 = 1 then r(i) := '1'; end if;
      t := t / 2;
    end loop;
    return r;
  end function;
begin
  process (all) is
    variable v, c0, c1, pl : m_t;
  begin
    v := ((x(15 downto 12), x(11 downto 8)), (x(7 downto 4), x(3 downto 0)));
    c0 := keep_col(v, 0);
    c1 := keep_col(v, 1);
    if k = '1' then
      y_col <= (c1(0, 0) & c1(0, 1) & c1(1, 0) & c1(1, 1)) xor x;
    else
      y_col <= (c0(0, 0) & c0(0, 1) & c0(1, 0) & c0(1, 1)) xor (x(7 downto 0) & x(15 downto 8));
    end if;
    y_bit <= keep_bit(x(3 downto 0), to_nat(n)) xor x(15 downto 12);
    y_par <= flip(x(7 downto 4));
    y_lft <= to_bv5(from_left(x(11 downto 8))) xor x(4 downto 0);
    pl := plain(v);
    y_pln <= (pl(0, 0) & pl(0, 1) & pl(1, 0) & pl(1, 1)) xor (x(11 downto 0) & x(15 downto 12));
  end process;
end architecture;
