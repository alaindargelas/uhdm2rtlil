-- A function slice WRITE whose bound and value come from an access object
-- (`v_result(1 to v_width) := v_line.all`, `v_width := v_line'length`;
-- NvcRegress array14, reduced from UVVM's string_methods_pkg).  The inliner
-- has no lowering for a select with a non-constant bound and dropped the
-- write with a warning, so the result kept its old value and the read
-- passed.  The target is now a placeholder of the simulation-only state,
-- and the read is refused when the design reads it (#2248).
use std.textio.all;

entity vhdl_access_dyn_slice_write_refused is
  port (a : in  bit_vector(3 downto 0);
        y : out bit);
end entity;

architecture rtl of vhdl_access_dyn_slice_write_refused is
  function f(x : bit_vector(3 downto 0)) return string is
    variable v_line   : line;
    variable v_result : string(1 to 4) := "0000";
    variable v_width  : natural;
  begin
    write(v_line, x);
    v_width := v_line'length;
    v_result(1 to v_width) := v_line.all;
    deallocate(v_line);
    return v_result;
  end function;
begin
  p : process (all) is
  begin
    y <= '0';
    if f(a) = "0101" then y <= '1'; end if;
  end process;
end architecture;
