-- One generic function instance per iteration of a for generate, all named
-- f, in an entity an SV generate block instantiates (#2401, Surelog #4816):
-- each iteration's call is bound to its own iteration's f.  Before the
-- Surelog fix every iteration called iteration 0's instance (M = 3, C = BASE).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity lanes is
  generic (BASE : natural := 0);
  port (x : in  std_logic_vector(7 downto 0);
        y : out std_logic_vector(4 * 10 - 1 downto 0));
end entity;

architecture rtl of lanes is
  function affine generic (M : natural; C : natural)
    parameter (v : std_logic_vector) return std_logic_vector is
  begin
    return std_logic_vector(resize(unsigned(v) * M + C, 10));
  end function;
begin
  g : for i in 0 to 3 generate
    function f is new affine generic map (M => 2 * i + 3, C => BASE + i);
  begin
    y(10 * i + 9 downto 10 * i) <= f(x);
  end generate;
end architecture;
