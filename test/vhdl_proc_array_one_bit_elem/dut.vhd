-- GhdlGna issue1549 with TUSER_WIDTH = 1: an array of std_logic_vector with
-- 1-bit ELEMENTS (`arr_t(0 to 1)(0 downto 0)`) handed to a procedure.  Each
-- element is laid out as wider ones are, the lowest index at the low end;
-- read or written as the bits of a vector, t(k) took the mirror element.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_proc_array_one_bit_elem is
  port (a0, a1 : in std_logic_vector(0 downto 0);
        check_1, check_2, check_3 : out boolean);
end;

architecture rtl of vhdl_proc_array_one_bit_elem is
  type data_t is record
    tuser : std_logic_vector;
  end record;
  type data_array_t is array (natural range <>) of data_t;
  type arr_t is array (natural range <>) of std_logic_vector;

  -- whole elements of the formal
  procedure rdb (constant t : arr_t; variable o1, o0 : out std_logic_vector) is
  begin
    o1 := t(1);
    o0 := t(0);
  end procedure;

  -- a local sized by the formal, written from a record field, read back
  procedure cpl (constant d : data_array_t; variable o1, o0 : out std_logic) is
    variable lt : arr_t(d'range)(0 downto 0);
  begin
    for i in d'range loop
      lt(i) := d(i).tuser;
    end loop;
    o1 := lt(1)(0);
    o0 := lt(0)(0);
  end procedure;

  -- whole-element writes of an out formal
  procedure cpo (constant t : arr_t; variable u : out arr_t) is
  begin
    for i in t'range loop
      u(i) := t(i);
    end loop;
  end procedure;
begin
  process (a0, a1) is
    variable s : arr_t(0 to 1)(0 downto 0);
    variable d : data_array_t(0 to 1)(tuser(0 downto 0));
    variable u : arr_t(0 to 1)(0 downto 0);
    variable v1, v0 : std_logic_vector(0 downto 0);
    variable y1, y0 : std_logic;
  begin
    s(0) := a0;
    s(1) := a1;
    rdb(s, v1, v0);
    check_1 <= v1 = a1 and v0 = a0;
    d := (0 => (tuser => a0), 1 => (tuser => a1));
    cpl(d, y1, y0);
    check_2 <= y1 = a1(0) and y0 = a0(0);
    cpo(s, u);
    check_3 <= u(1) = a1 and u(0) = a0;
  end process;
end;
