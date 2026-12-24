-- To_X01 maps 'U', 'W', 'Z', '-' to 'X'; resize and an aggregate with a
-- '-' element pass a metavalue on.  None of these compares is FALSE.
library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity vhdl_std_ulogic_meta_func_result_refused is
  port (a : in std_logic; u : in unsigned(1 downto 0); sel : in std_logic; check_1, check_2, check_3 : out boolean);
end;
architecture rtl of vhdl_std_ulogic_meta_func_result_refused is
  signal x : std_logic := '0';
  signal r : unsigned(3 downto 0) := (others => '0');
  signal d : std_logic_vector(1 downto 0) := "00";
begin
  x <= To_X01(a);
  r <= resize(u, 4);
  d <= (others => '-') when sel = '1' else "00";
  check_1 <= not (x = 'X');
  check_2 <= r(0) /= 'X';
  check_3 <= d(0) /= '-';
end;
