-- #2281: a compile-time call whose formal is an unconstrained array
-- indexed by INTEGER (fixed_pkg's shape) must see the actual's own range.
package p is
  type sv is array (integer range <>) of bit;
  function hi_lo (v : sv) return bit_vector;   -- 'high & 'low & 'length, 4 bits each
  function top_bit (v : sv) return bit;          -- v(v'high)
end package;
package body p is
  function hi_lo (v : sv) return bit_vector is
    variable r : bit_vector(11 downto 0);
    function b4 (n : integer) return bit_vector is
      variable x : bit_vector(3 downto 0); variable k : integer := n mod 16;
    begin
      for i in 0 to 3 loop
        if (k / (2**i)) mod 2 = 1 then x(i) := '1'; else x(i) := '0'; end if;
      end loop;
      return x;
    end function;
  begin
    r := b4(v'high) & b4(v'low) & b4(v'length);
    return r;
  end function;
  function top_bit (v : sv) return bit is
  begin return v(v'high); end function;
end package body;
use work.p.all;
entity vhdl_func_uplevel_actual_local_range is
  port (a : in bit_vector(11 downto 0); y : out bit_vector(11 downto 0);
        b : in bit; t : out bit);
end;
architecture rtl of vhdl_func_uplevel_actual_local_range is
  constant z : sv(7 downto -3) := "10000000000";
  constant w : sv(2 to 5)      := "0001";
  constant cz : bit_vector(11 downto 0) := hi_lo(z);
  constant cw : bit_vector(11 downto 0) := hi_lo(w);
  function wrap (n : integer) return bit_vector is
    variable q : sv(n downto -3) := (others => '0');
  begin return hi_lo(q); end function;
  constant cn : bit_vector(11 downto 0) := wrap(4);
begin
  y <= a xor cz xor cw xor cn;   -- 7DB xor 525 xor 4D8 (4,-3,8)                -- 7, -3 (mod 16 = 13), 11  -> x"7DB"
  t <= b xor top_bit(z) xor top_bit(w); -- z(7) = '1', w(5) = '1'
end;
