-- An assertion inside a loop of an inlined procedure reads the procedure's
-- formal (#2168, NvcUnitCob lower/issue1350): it failed the read with
-- "Could not find wire 'v' for bit select".  A generic-mapped procedure,
-- called concurrently, as in the NVC case.
package vhdl_proc_loop_assert_pkg is
  procedure gen_proc
    generic   (constant n : positive)
    parameter (constant v : bit_vector(n - 1 downto 0); signal o : out bit_vector(n - 1 downto 0));
end package;

package body vhdl_proc_loop_assert_pkg is
  procedure gen_proc
    generic   (constant n : positive)
    parameter (constant v : bit_vector(n - 1 downto 0); signal o : out bit_vector(n - 1 downto 0))
  is
  begin
    for i in n - 1 downto 0 loop
      assert v(i) = '0' report "bit set";
    end loop;
    o <= not v;
  end procedure;
end package body;

use work.vhdl_proc_loop_assert_pkg.all;

entity vhdl_proc_loop_assert is
  port (a : in bit_vector(2 downto 0); y : out bit_vector(2 downto 0));
end entity;

architecture rtl of vhdl_proc_loop_assert is
  procedure proc is new gen_proc generic map (n => 3);
begin
  call : proc(a, y);
end architecture;
