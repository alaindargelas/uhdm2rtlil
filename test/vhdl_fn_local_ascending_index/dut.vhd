-- #2183: element writes and reads through a variable index on ASCENDING
-- function locals and formals (std_logic_vector and bit_vector).
library ieee; use ieee.std_logic_1164.all;
entity vhdl_fn_local_ascending_index is
  port (a : in  std_logic_vector(15 to 20);
        x : in  bit_vector(0 to 3);
        k : in  natural range 0 to 3;
        s : in  bit;
        b : out std_logic_vector(15 to 20);   -- a reversed, written at inidx
        c : out bit_vector(0 to 3);           -- x copied element by element
        d : out bit_vector(0 to 3);           -- x with element k set to s
        e : out bit);                         -- x(k)
end entity;
architecture rtl of vhdl_fn_local_ascending_index is
  function rev(v : std_logic_vector(15 to 20)) return std_logic_vector is
    variable rv : std_logic_vector(15 to 20);
    variable inidx : natural := 20;
  begin
    for outidx in 15 to 20 loop
      rv(inidx) := v(outidx);
      inidx := inidx - 1;
    end loop;
    return rv;
  end function;
  function cp(v : bit_vector(0 to 3)) return bit_vector is
    variable r : bit_vector(0 to 3);
  begin
    for i in 0 to 3 loop
      r(i) := v(i);
    end loop;
    return r;
  end function;
  function setk(v : bit_vector(0 to 3); n : natural; b : bit) return bit_vector is
    variable r : bit_vector(0 to 3);
  begin
    r := v;
    r(n) := b;
    return r;
  end function;
  function pick(v : bit_vector(0 to 3); n : natural) return bit is
  begin
    return v(n);
  end function;
begin
  b <= rev(a);
  c <= cp(x);
  d <= setk(x, k, s);
  e <= pick(x, k);
end architecture;
