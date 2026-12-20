-- A for loop in a function bounded by a RUN-TIME formal (#2332):
-- `for i in 1 to k loop` was dropped, silently, and the function returned
-- its variable from before the loop.  It is unrolled up to the largest
-- value the bound's significant bits can hold, each iteration running only
-- while i <= k.  Its refused twin (a bound wider than 8 bits) is
-- vhdl_func_runtime_loop_bound_wide_refused.
entity vhdl_func_runtime_loop_bound is
  port ( n : in natural range 0 to 6;
         k : in natural range 0 to 7;
         v : in bit_vector(7 downto 0);
         y : out integer range 0 to 300;
         c : out integer range 0 to 8 );
end entity;
architecture rtl of vhdl_func_runtime_loop_bound is
  function tri (m : natural) return integer is
    variable acc : integer := 0;
  begin
    for i in 1 to m loop
      acc := acc + 11 * i;
    end loop;
    return acc;
  end function;
  function ones_up_to (b : bit_vector(7 downto 0); m : natural) return integer is
    variable cnt : integer := 0;
  begin
    for i in 0 to m loop
      if b(i) = '1' then
        cnt := cnt + 1;
      end if;
    end loop;
    return cnt;
  end function;
begin
  y <= tri(n);
  c <= ones_up_to(v, k);
end architecture;
