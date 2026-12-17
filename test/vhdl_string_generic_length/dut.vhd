-- S'length and S(S'left) of a STRING generic (#2181): 8 bits per character,
-- indexed 1 to n.  u_set overrides S, u_def keeps the default.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_string_generic_length_sub is
  generic (S : string := "ab");
  port (x   : in  std_logic_vector(7 downto 0);
        len : out std_logic_vector(7 downto 0);    -- x + S'length
        chr : out std_logic_vector(7 downto 0));   -- x xor S(S'left)
end entity;
architecture rtl of vhdl_string_generic_length_sub is
begin
  len <= std_logic_vector(unsigned(x) + S'length);
  chr <= x xor std_logic_vector(to_unsigned(character'pos(S(S'left)), 8));
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity vhdl_string_generic_length is
  port (x : in std_logic_vector(7 downto 0);
        l1, c1, l2, c2 : out std_logic_vector(7 downto 0));
end entity;
architecture rtl of vhdl_string_generic_length is
begin
  u_set : entity work.vhdl_string_generic_length_sub generic map (S => "xyz")
    port map (x => x, len => l1, chr => c1);
  u_def : entity work.vhdl_string_generic_length_sub
    port map (x => x, len => l2, chr => c2);
end architecture;
