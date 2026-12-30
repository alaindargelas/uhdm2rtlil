-- resize(signed(s), n) where n is maximum() of an expression holding abs()
-- of a generic sign-extends (#2526): the abs of a constant folds, so the
-- size is a constant.  Every size here is 10.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_resize_signed_max_abs_generic is
  generic (W : integer := 6);
  port (s : in std_logic_vector(5 downto 0);
        z1, z2, z3, z4, z5 : out std_logic_vector(9 downto 0));
end entity;
architecture rtl of vhdl_resize_signed_max_abs_generic is
begin
  z1 <= std_logic_vector(resize(signed(s), maximum(z1'length, abs(W - 1) + 1)));
  z2 <= std_logic_vector(resize(signed(s), maximum(z2'length, W)));
  z3 <= std_logic_vector(resize(signed(s), maximum(10, abs(W - 1) + 1)));
  z4 <= std_logic_vector(resize(signed(s), z4'length));
  z5 <= std_logic_vector(resize(signed(s), maximum(abs(1 - W) + 5, 4)));
end architecture;
