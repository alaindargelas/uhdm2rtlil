-- GhdlGna issue1549: a procedure formal of an unconstrained array type over
-- records with an UNCONSTRAINED field (`data : data_array_t`, data_t's
-- tuser a std_logic_vector) takes the field's width from the actual's
-- element subtype (`data_array_t(0 to 1)(tuser(2 downto 0))`).  The
-- record has a constrained field too, after the open one.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_proc_record_open_field_formal is
  port (a : in std_logic_vector(2 downto 0); b : in std_logic;
        check_1, check_2, check_3, check_4, check_5 : out boolean);
end;

architecture rtl of vhdl_proc_record_open_field_formal is
  type data_t is record
    tuser : std_logic_vector;
    flag  : std_logic;
  end record;
  type data_array_t is array (natural range <>) of data_t;
  type slv_array_t is array (natural range <>) of std_logic_vector;

  procedure split (constant data : data_array_t;
                   variable tu : out slv_array_t; variable fl : out std_logic_vector) is
  begin
    for i in data'range loop
      tu(i) := data(i).tuser;
      fl(i) := data(i).flag;
    end loop;
  end procedure;

  -- bit 0 of each element's open field (GhdlGna issue1549 ent4's
  -- `data(i).tuser(0)`)
  procedure lsb (constant data : data_array_t; variable z : out std_logic_vector) is
  begin
    for i in data'range loop
      z(i) := data(i).tuser(0);
    end loop;
  end procedure;
begin
  process (a, b) is
    variable d : data_array_t(0 to 1)(tuser(2 downto 0));
    variable tu : slv_array_t(0 to 1)(2 downto 0);
    variable fl : std_logic_vector(0 to 1);
    variable z : std_logic_vector(0 to 1);
  begin
    d := (0 => (tuser => a, flag => b), 1 => (tuser => not a, flag => '1'));
    split(d, tu, fl);
    check_1 <= tu(0) = a;
    check_2 <= tu(1) = not a;
    check_3 <= fl(0) = b;
    check_4 <= fl(1) = '1';
    lsb(d, z);
    check_5 <= z(0) = a(0) and z(1) = not a(0);
  end process;
end;
