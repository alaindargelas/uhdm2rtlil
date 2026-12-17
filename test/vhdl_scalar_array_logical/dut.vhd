-- #2195: a VHDL-2008 logical operator between a scalar and an array
-- applies the scalar to every element.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_scalar_array_logical is
  port (b  : in  std_logic;
        d  : in  std_logic_vector(7 downto 0);
        c1 : out std_logic_vector(7 downto 0);   -- b and d
        c2 : out std_logic_vector(7 downto 0);   -- d or b
        c3 : out std_logic_vector(7 downto 0);   -- b xor d
        c4 : out std_logic_vector(7 downto 0));  -- d nand b
end entity;
architecture a of vhdl_scalar_array_logical is
begin
  c1 <= b and d;
  c2 <= d or b;
  c3 <= b xor d;
  c4 <= d nand b;
end architecture;
