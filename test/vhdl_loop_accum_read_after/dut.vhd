-- A loop that updates k and then reads it into s (#2399):
--   for i in v'range loop k := k + 1; if v(i) = '1' then s := s + k; ...
-- k was threaded as a loop accumulator, mapped to its value at ITERATION
-- ENTRY for the whole body, so s read the previous iteration's k.
-- Surelog Vhdl2019Cob lrm/lrm_array_discrete_index.
entity vhdl_loop_accum_read_after is
  port (a : in bit_vector(3 downto 0);
        b : in natural range 0 to 15;
        y : out natural range 0 to 15;
        z : out natural range 0 to 63);
end entity;
architecture rtl of vhdl_loop_accum_read_after is
  -- The weight of bit v(i) is its position from the left, 1-based.
  function wsum (v : bit_vector) return natural is
    variable s : natural := 0;
    variable k : natural := 0;
  begin
    for i in v'range loop
      k := k + 1;
      if v(i) = '1' then
        s := s + k;
      end if;
    end loop;
    return s;
  end;
  -- k counts up from x; s adds each new k.
  function tri (x : natural) return natural is
    variable s : natural := 0;
    variable k : natural;
  begin
    k := x;
    for i in 0 to 2 loop
      k := k + 1;
      s := s + k;
    end loop;
    return s;
  end;
begin
  y <= wsum(a);
  z <= tri(b);
end architecture;
