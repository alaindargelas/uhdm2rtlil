-- Writes to a field, and to single bits of a field, of a function-LOCAL
-- record (#2207): `r.f := k` and `r.f(i) := ...` were lost, and so was the
-- loop over `r.f'range`, both inlined and folded at elaboration.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_fn_local_record_field_bits is
  port (m      : in  std_logic_vector(3 downto 0);
        y1     : out std_logic_vector(3 downto 0);   -- not m, bit by bit
        y2     : out std_logic_vector(3 downto 0);   -- m with bit 2 inverted
        y3     : out std_logic_vector(3 downto 0));  -- m xor ones (folded)
end entity;
architecture a of vhdl_fn_local_record_field_bits is
  type rec_t is record
    f : std_logic_vector(3 downto 0);
  end record;
  subtype r4 is rec_t;
  function inv(k : std_logic_vector(3 downto 0)) return rec_t is
    variable r : rec_t;
  begin
    r.f := k;
    for i in r.f'range loop r.f(i) := not r.f(i); end loop;
    return r;
  end function;
  function setb(k : std_logic_vector(3 downto 0)) return rec_t is
    variable r : rec_t;
  begin
    r.f := k;
    r.f(2) := not k(2);
    return r;
  end function;
  function ones return r4 is
    variable r : r4;
  begin
    for i in r.f'range loop r.f(i) := '1'; end loop;
    return r;
  end function;
  signal s1, s2, s3 : rec_t;
begin
  s1 <= inv(m);
  s2 <= setb(m);
  s3 <= ones;
  y1 <= s1.f;
  y2 <= s2.f;
  y3 <= m xor s3.f;
end architecture;
