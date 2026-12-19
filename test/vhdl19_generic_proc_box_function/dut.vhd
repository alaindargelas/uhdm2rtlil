-- A generic PROCEDURE instance whose generic function is defaulted by box
-- (#2201, GHDL issue3020): `procedure bp is new gp generic map (ta => bit,
-- tb => bit_vector)`, where gp's `function hit ... is <>` binds to the
-- package's `hit`.  Two defects: the copy of bp's body the call reaches has
-- the `hit` call UNBOUND ("Function definition not found"), and a procedure
-- formal of an unconstrained bit_vector type (here tb) measured one bit, so
-- hit searched only vb(0).  `ones` exercises the second alone.
package vhdl19_generic_proc_box_function_pk is
  function hit(a : bit; b : bit_vector) return boolean;
  procedure gp generic (type ta; type tb; function hit(a : ta; b : tb) return boolean is <>)
    parameter (va : ta; vb : tb; r : out boolean);
  procedure bp is new gp generic map (ta => bit, tb => bit_vector);
  procedure ones(v : bit_vector; n : out natural);
end package;
package body vhdl19_generic_proc_box_function_pk is
  function hit(a : bit; b : bit_vector) return boolean is
  begin
    for i in b'range loop if b(i) = a then return true; end if; end loop;
    return false;
  end function;
  procedure gp generic (type ta; type tb; function hit(a : ta; b : tb) return boolean is <>)
    parameter (va : ta; vb : tb; r : out boolean) is
  begin
    r := hit(va, vb);
  end procedure;
  procedure ones(v : bit_vector; n : out natural) is
    variable c : natural := 0;
  begin
    for i in v'range loop if v(i) = '1' then c := c + 1; end if; end loop;
    n := c;
  end procedure;
end package body;

use work.vhdl19_generic_proc_box_function_pk.all;
entity vhdl19_generic_proc_box_function is
  port ( e : in bit; v : in bit_vector(3 downto 0);
         found : out boolean; cnt : out natural range 0 to 4 );
end entity;
architecture a of vhdl19_generic_proc_box_function is
begin
  process (e, v) is
    variable r : boolean;
    variable n : natural;
  begin
    bp(e, v, r);
    found <= r;
    ones(v, n);
    cnt <= n;
  end process;
end architecture;
