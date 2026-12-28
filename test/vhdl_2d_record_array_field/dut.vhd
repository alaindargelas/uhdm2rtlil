-- A field of an element of a 2-D array of records, `c(i, j).field` (#2502):
-- read and written, on a process variable and on a clocked signal.  It read
-- 0 ("Could not resolve struct member access"), a field write was
-- dropped, and an `others` aggregate of records lost its fields.
package vhdl_2d_record_array_field_pkg is
  type rc_t is record
    value : bit_vector(3 downto 0);
    tag   : bit_vector(1 to 2);
  end record;
  type rtc_t is array (0 to 1, 0 to 1) of rc_t;
end package;

use work.vhdl_2d_record_array_field_pkg.all;

entity vhdl_2d_record_array_field is
  port (clk : in  bit;
        a   : in  bit_vector(3 downto 0);
        b   : in  bit_vector(1 to 2);
        d   : in  bit_vector(3 downto 0);
        e00, e01, e10, e11 : out bit_vector(5 downto 0);
        v   : out bit_vector(3 downto 0);
        s01, s10 : out bit_vector(5 downto 0));
end entity;

architecture rtl of vhdl_2d_record_array_field is
  signal m : rtc_t;
begin
  process (all) is
    variable c : rtc_t;
    variable r : rc_t;
  begin
    c := (others => (others => (d, b)));
    c(1, 0) := (d xor "0101", b);
    c(0, 1).value := a;
    c(1, 1).tag := not b;
    c(0, 0).tag := c(1, 1).tag xor d(1 downto 0);
    r := c(0, 0); e00 <= r.value & r.tag;
    r := c(0, 1); e01 <= r.value & r.tag;
    r := c(1, 0); e10 <= r.value & r.tag;
    r := c(1, 1); e11 <= r.value & r.tag;
    v <= c(1, 0).value xor c(0, 1).value;
  end process;

  process (clk) is
  begin
    if rising_edge(clk) then
      m(0, 1).value <= a;
      m(0, 1).tag <= b;
      m(1, 0) <= (d xor "0101", not b);
    end if;
  end process;
  s01 <= m(0, 1).value & m(0, 1).tag;
  s10 <= m(1, 0).value & m(1, 0).tag;
end architecture;
