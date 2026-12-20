-- A function whose return value is a CALL (`return g(v);`, #2330), where
-- the callee returns from inside an if / else: the caller's unconstrained
-- `bit_vector` result was measured as one bit and the value read 0 for
-- every input.  Also a chain of two such callers, and a callee with a
-- constrained return type.
entity vhdl_func_return_call is
  port ( b : in bit_vector(3 downto 0);
         s : in bit_vector(5 downto 0);
         y, y2 : out bit_vector(3 downto 0);
         z : out bit_vector(5 downto 0) );
end entity;
architecture rtl of vhdl_func_return_call is
  function g (x : bit_vector(3 downto 0)) return bit_vector is
  begin
    if x(3) = '1' then
      return x(2 downto 0) & x(3);
    else
      return not x;
    end if;
  end function;
  function f (v : bit_vector(3 downto 0)) return bit_vector is
  begin
    return g(v);
  end function;
  function f2 (v : bit_vector(3 downto 0)) return bit_vector is
  begin
    return f(v(2 downto 0) & v(3));
  end function;
  subtype w6 is bit_vector(5 downto 0);
  function h (x : bit_vector) return w6 is
  begin
    if x(x'right) = '1' then
      return x(x'left - 1 downto x'right) & '0';
    end if;
    return '1' & x(x'left downto x'right + 1);
  end function;
  function k (v : bit_vector) return bit_vector is
  begin
    return h(v);
  end function;
begin
  y <= f(b);
  y2 <= f2(b);
  z <= k(s);
end architecture;
