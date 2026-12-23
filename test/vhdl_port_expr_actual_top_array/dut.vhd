-- An instance port whose actual is an expression reading an unpacked-array
-- port of the top module (#2443).
package p is
  subtype iv4 is integer_vector(1 to 4);
  function inc (x : integer_vector) return iv4;
  function first (x : integer_vector) return integer;
end;
package body p is
  function inc (x : integer_vector) return iv4 is
    variable r : integer_vector(1 to 4);
    alias xx : integer_vector(1 to 4) is x;
  begin
    for i in 1 to 4 loop r(i) := xx(i) + 1; end loop;
    return r;
  end function;
  function first (x : integer_vector) return integer is
  begin
    return x(x'left);
  end function;
end;
entity sub is port (pi : in integer_vector; po : out integer_vector); end;
architecture rtl of sub is begin
  po(po'left) <= pi(pi'left) * 3;
  po(po'left + 1 to po'right) <= pi(pi'left + 1 to pi'right);
end;
entity subs is port (a : in integer; b : out integer); end;
architecture rtl of subs is begin b <= a * 3; end;
use work.p.all;
entity vhdl_port_expr_actual_top_array is
  port (si : in integer_vector(1 to 4);
        so, sr : out integer_vector(1 to 4);
        y1, y2 : out integer);
end;
architecture rtl of vhdl_port_expr_actual_top_array is
begin
  u: entity work.sub port map (pi => inc(si), po => so);
  r: entity work.sub port map (pi => si, po => sr);
  u1: entity work.subs port map (a => si(1), b => y1);
  u2: entity work.subs port map (a => first(si), b => y2);
end;
