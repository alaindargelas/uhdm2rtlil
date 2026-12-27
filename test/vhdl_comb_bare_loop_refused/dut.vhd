-- A bare `loop` whose exit depends on a SIGNAL (#2489): the process is
-- combinational, and no lowering models the loop.  It was dropped with a
-- warning (y read 0); it is refused by name.  Twin: vhdl_run_once_bare_loop.
entity vhdl_comb_bare_loop_refused is
  port (a : in  integer range 0 to 15;
        y : out integer range 0 to 15);
end entity;

architecture rtl of vhdl_comb_bare_loop_refused is
begin
  process (all) is
    variable n : integer range 0 to 15;
  begin
    n := 0;
    loop
      exit when n = a;
      n := n + 1;
    end loop;
    y <= n;
  end process;
end architecture;
