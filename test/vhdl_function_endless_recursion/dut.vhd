-- A function that calls itself on every path never returns (#2118, GhdlGna
-- bug021): `crc(3 downto 0)` inside `function crc` names the function, not
-- its parameter.  No hardware implements it, so the read fails, naming the
-- function, instead of the call becoming a constant.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_function_endless_recursion is
  port (clk : in std_logic; q : out std_logic_vector(3 downto 0));
end entity;

architecture rtl of vhdl_function_endless_recursion is
  function crc(v : std_logic_vector(3 downto 0)) return std_logic_vector is
  begin
    return crc(v) xor v;
  end function;
  constant K : std_logic_vector(3 downto 0) := crc("0101");
begin
  q <= K;
end architecture;
