-- A for loop in a function whose run-time bound is wider than 8 bits
-- (#2332): not unrolled, and refused rather than dropped (the function
-- returned 0, silently).  Its passing twin is vhdl_func_runtime_loop_bound.
entity vhdl_func_runtime_loop_bound_wide_refused is
  port ( n : in natural range 0 to 1000; y : out integer );
end entity;
architecture rtl of vhdl_func_runtime_loop_bound_wide_refused is
  function tri (m : natural) return integer is
    variable acc : integer := 0;
  begin
    for i in 1 to m loop
      acc := acc + i;
    end loop;
    return acc;
  end function;
begin
  y <= tri(n);
end architecture;
