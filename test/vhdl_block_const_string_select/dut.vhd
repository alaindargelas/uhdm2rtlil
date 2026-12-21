-- nvc attr10: a select of a string constant declared in a PROCESS, and a
-- select of a VALUE with a run-time index.
--   * `constant s : string := "1234";` inside a process arrives as a
--     parameter whose value lives on the process block's param_assign;
--     not found, s(i) read bit i of nothing (0 or 1);
--   * `integer'image(n)(k)` and `inv(x)(j)` with k / j inputs: only a
--     constant index was handled, a run-time one read 0.  inv returns the
--     constrained subtype nib (3 downto 0): `not v` alone is indexed
--     1 to 4 by std_logic_1164, where inv(x)(0) is out of range.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_block_const_string_select is
  port (k : in integer range 0 to 3;
        j : in integer range 0 to 3;
        d : in std_logic_vector(7 downto 0);
        x : in std_logic_vector(3 downto 0);
        o_loc1, o_lock, o_img : out std_logic_vector(7 downto 0);
        o_inv : out std_logic);
end entity;
architecture rtl of vhdl_block_const_string_select is
  constant n : integer := 5678;
  subtype nib is std_logic_vector(3 downto 0);
  function inv (v : nib) return nib is
  begin
    return not v;
  end function;
begin
  process (all) is
    constant s : string := "1234";
  begin
    o_loc1 <= std_logic_vector(to_unsigned(character'pos(s(1)), 8)) xor d;
    o_lock <= std_logic_vector(to_unsigned(character'pos(s(k + 1)), 8)) xor d;
  end process;
  o_img <= std_logic_vector(to_unsigned(character'pos(integer'image(n)(k + 1)), 8)) xor d;
  o_inv <= inv(x)(j);
end architecture;
