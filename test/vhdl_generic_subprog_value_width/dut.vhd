-- A value generic of an UNCONSTRAINED array type on a generic subprogram
-- (`function id1 is new gid generic map (init => to_unsigned(5, 4))`,
-- #2339): the function returning it measured one bit, as did a local of
-- `init'subtype`.  It is as wide as the generic's actual.
library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity vhdl_generic_subprog_value_width is
  port ( a : in unsigned(3 downto 0);
         b : in bit_vector(3 downto 0);
         y1, y2, y4, y5 : out unsigned(3 downto 0);
         y3 : out bit_vector(3 downto 0) );
end entity;
architecture rtl of vhdl_generic_subprog_value_width is
  function gid generic (init : unsigned) return unsigned is
  begin
    return init;
  end function;
  function id1 is new gid generic map (init => to_unsigned(5, 4));
  function id2 is new gid generic map (init => unsigned'("1001"));
  function gidb generic (init : bit_vector) return bit_vector is
  begin
    return init;
  end function;
  function id3 is new gidb generic map (init => bit_vector'("0110"));
  function gsum generic (init : unsigned) return unsigned is
    variable rv : init'subtype := init;
  begin
    rv := rv + 3;
    return rv;
  end function;
  function sum is new gsum generic map (init => to_unsigned(2, 4));
  function gidc generic (init : unsigned(3 downto 0)) return unsigned is
  begin
    return init;
  end function;
  function id4 is new gidc generic map (init => to_unsigned(12, 4));
begin
  y1 <= id1 xor a;
  y2 <= id2 xor a;
  y3 <= id3 xor b;
  y4 <= sum xor a;
  y5 <= id4 xor a;
end architecture;
