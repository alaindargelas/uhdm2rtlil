-- A function returning an unconstrained vector built by an IEEE conversion
-- sized by its last argument (#2375): `return std_logic_vector(
-- to_unsigned(character'pos(ch), 8));`.  The reader converts to_unsigned by
-- name and never inlines its body, so the return measured one bit and
-- code(c) read 8'h01; the compile-time fold of code('1') read x
-- (the evaluator had no character'pos).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_func_ieee_conv_return_width is
  port (cv : in std_logic_vector(7 downto 0);
        d : in std_logic_vector(7 downto 0);
        s : in signed(3 downto 0);
        o_fn, o_k : out std_logic_vector(7 downto 0);
        o_rs : out std_logic_vector(5 downto 0));
end entity;
architecture rtl of vhdl_func_ieee_conv_return_width is
  signal c : character;
  function code (ch : character) return std_logic_vector is
  begin
    return std_logic_vector(to_unsigned(character'pos(ch), 8));
  end function;
  function widen (v : signed) return std_logic_vector is
  begin
    return std_logic_vector(resize(v, 6));
  end function;
begin
  c <= character'val(to_integer(unsigned(cv)));
  o_fn <= code(c);
  o_k  <= code('1') xor d;
  o_rs <= widen(s);
end architecture;
