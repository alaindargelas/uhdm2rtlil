-- A package constant whose initialiser reaches simulation-only state (a
-- method of a protected shared variable), as VUnit's loggers do (#2222):
-- elaboration cannot compute it.  Evaluated as a constant, ids_until's
-- recursion -- which ends only through the shared counter -- never ended and
-- the read failed with "recurses without end".  The constant is left
-- unknown; the design, which does not use it, reads, and a pure function of
-- the same package still folds.  A procedure over the counter, called from
-- the design, writes nothing the design reads.
package reg_pkg is
  type store_t is protected
    impure function next_id return natural;
  end protected;
  impure function ids_until(n : natural) return natural;
  procedure note(n : natural);
  function clog2(n : positive) return natural;
  constant first_id : natural;
end package;

package body reg_pkg is
  type store_t is protected body
    variable count : natural := 0;
    impure function next_id return natural is
    begin
      count := count + 1;
      return count;
    end function;
  end protected body;
  shared variable store : store_t;

  impure function ids_until(n : natural) return natural is
    constant id : natural := store.next_id;
  begin
    if id >= n then
      return id;
    end if;
    return ids_until(n);
  end function;

  -- A procedure over the shared counter: simulation only.
  procedure note(n : natural) is
    variable id : natural;
  begin
    for i in 1 to n loop
      id := store.next_id;
    end loop;
  end procedure;

  function clog2(n : positive) return natural is
    variable r : natural := 0;
  begin
    while 2 ** r < n loop
      r := r + 1;
    end loop;
    return r;
  end function;

  constant first_id : natural := ids_until(3);
end package body;

use work.reg_pkg.all;
entity vhdl_sim_state_function is
  port (a : in  integer range 0 to 15;
        y : out integer range 0 to 31;
        w : out integer range 0 to 15);
end entity;
architecture test of vhdl_sim_state_function is
begin
  process (a)
  begin
    note(a);
    y <= a + 1;
  end process;
  w <= clog2(100);
end architecture;
