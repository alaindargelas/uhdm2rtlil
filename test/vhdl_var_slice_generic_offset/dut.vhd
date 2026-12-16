-- A VHDL slice with VARIABLE bounds a generic expression apart (#2119):
-- `d(to_integer(s)*W + W-1 downto to_integer(s)*W)`.  The bounds' affine
-- forms had no term for the call `to_integer(s)`, so the window was not
-- recognised and y read d(W-1 downto 0) for every s.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_var_slice_generic_offset is
  generic (W : integer := 4);
  port (d : in std_logic_vector(4*W-1 downto 0);
        s : in unsigned(1 downto 0);
        y : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of vhdl_var_slice_generic_offset is
begin
  y <= d(to_integer(s)*W + W-1 downto to_integer(s)*W);
end architecture;
