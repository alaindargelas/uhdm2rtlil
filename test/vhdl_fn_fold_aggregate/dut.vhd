-- Aggregates in a function body folded at compile time (#2206): a record
-- aggregate returned by get_rec, `(others => '1')` assigned to a local, and a
-- field selected from a parameterless call's result (`get_rec.y`).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_fn_fold_aggregate is
  port (a : in  std_logic_vector(3 downto 0);
        b : in  integer range 0 to 15;
        y : out std_logic_vector(3 downto 0);
        s : out integer range 0 to 31;
        t : out integer range 0 to 31);
end entity;
architecture rtl of vhdl_fn_fold_aggregate is
  type rec_t is record
    x : integer_vector(0 to 1);
    y : integer;
  end record;
  function get_rec return rec_t is
  begin
    return (x => (5, 6), y => 7);
  end function;
  subtype r_t is std_logic_vector(3 downto 0);
  function ones return r_t is
    variable r : r_t;
  begin
    r := (others => '1');
    return r;
  end function;
  signal s2 : rec_t;
begin
  s2 <= get_rec;
  y  <= a xor ones;
  s  <= b + s2.x(1) - s2.x(0);
  t  <= b + get_rec.y;
end architecture;
