-- A plain SHARED VARIABLE declared in a package (#2256) is one object
-- shared by every process that uses it, written here through a package
-- procedure (UVVM's set_alert_stop_limit on shared_stop_limit).  It
-- belongs to no module: an element write failed on "Could not find wire",
-- and a bare reference fabricated a 1-bit wire with only a warning.
-- read_uhdm does not build such state, so it must be refused by name.
package p is
  type cnt_arr is array (0 to 3) of natural;
  shared variable stop_limit : cnt_arr := (others => 0);
  procedure set_limit (i : natural; v : natural);
end package;

package body p is
  procedure set_limit (i : natural; v : natural) is
  begin
    stop_limit(i) := v;
  end procedure;
end package body;

use work.p.all;

entity vhdl_package_shared_variable is
  port (a : in natural range 0 to 3; z : out natural range 0 to 3);
end entity;

architecture rtl of vhdl_package_shared_variable is
begin
  process (a)
  begin
    set_limit(a, 1);
    z <= a;
  end process;
end architecture;
