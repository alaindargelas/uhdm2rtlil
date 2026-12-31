-- With ieee.std_logic_unsigned visible, `=` and `<` of std_logic_vectors
-- are its NUMERIC overloads: x"07" = "0111" is TRUE.  The predefined
-- array relations (#2563) must not apply.  The UHDM model binds no
-- operator overload, so the reader keeps the numeric reading whenever the
-- package is in the design.
library ieee; use ieee.std_logic_1164.all; use ieee.std_logic_unsigned.all;
entity vhdl_slv_unsigned_rel_numeric is
  port (a : in std_logic_vector(7 downto 0); b : in std_logic_vector(3 downto 0); y_eq, y_lt : out std_logic);
end;
architecture r of vhdl_slv_unsigned_rel_numeric is
begin
  y_eq <= '1' when a = b else '0';
  y_lt <= '1' when a < b else '0';
end;
