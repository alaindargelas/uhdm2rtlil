-- A descending for loop in a function whose LEFT bound is an expression
-- over an attribute of an unconstrained formal (`for i in p'length - 1
-- downto 0`, #2359): the init `i := p'length - 1` was folded without the
-- formal's actual and the loop assigned no element.  Inlined (a run-time
-- argument) and folded (a constant one), beside the ascending and
-- 'high / 'low forms that already worked.
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_func_desc_loop_attr_init is
  port (x : in std_logic_vector(3 downto 0);
        y_desc, y_asc, y_hl, y_rev, y_k : out std_logic_vector(3 downto 0));
end entity;
architecture rtl of vhdl_func_desc_loop_attr_init is
  function cpd (p : std_logic_vector) return std_logic_vector is
    variable r : std_logic_vector(3 downto 0);
  begin
    for i in p'length - 1 downto 0 loop
      r(i) := p(i);
    end loop;
    return r;
  end function;
  function cpu (p : std_logic_vector) return std_logic_vector is
    variable r : std_logic_vector(3 downto 0);
  begin
    for i in 0 to p'length - 1 loop
      r(i) := p(i);
    end loop;
    return r;
  end function;
  function cph (p : std_logic_vector) return std_logic_vector is
    variable r : std_logic_vector(3 downto 0);
  begin
    for i in p'high downto p'low loop
      r(i) := p(i);
    end loop;
    return r;
  end function;
  function rev (p : std_logic_vector) return std_logic_vector is
    variable r : std_logic_vector(p'length - 1 downto 0);
  begin
    for i in p'length - 1 downto 0 loop
      r(p'length - 1 - i) := p(i);
    end loop;
    return r;
  end function;
  constant C4 : std_logic_vector(3 downto 0) := "1101";
  constant K : std_logic_vector(3 downto 0) := rev(C4);
begin
  y_desc <= cpd(x);
  y_asc  <= cpu(x);
  y_hl   <= cph(x);
  y_rev  <= rev(x);
  y_k    <= K xor x;
end architecture;
