-- #2185: T'pred(v) / T'succ(v) of a function-local VARIABLE.
entity vhdl_fn_local_pred_succ is
  port (x : in  bit_vector(0 to 3);
        y : out bit_vector(0 to 3);   -- reversed, index walked by 'pred
        z : out bit_vector(0 to 3));  -- rotated left by one, walked by 'succ
end entity;
architecture a of vhdl_fn_local_pred_succ is
  function rev(v : bit_vector(0 to 3)) return bit_vector is
    variable r : bit_vector(0 to 3);
    variable j : natural := 3;
  begin
    for i in v'range loop
      r(j) := v(i);
      if j /= 0 then
        j := natural'pred(j);
      end if;
    end loop;
    return r;
  end function;
  function rotl(v : bit_vector(0 to 3)) return bit_vector is
    variable r : bit_vector(0 to 3);
    variable j : natural := 1;
  begin
    for i in 0 to 3 loop
      r(i) := v(j);
      if j = 3 then
        j := 0;
      else
        j := natural'succ(j);
      end if;
    end loop;
    return r;
  end function;
begin
  y <= rev(x);
  z <= rotl(x);
end architecture;
