-- A string literal of an array of a design-declared CHARACTER enumeration
-- holds enumeration POSITIONS, not ASCII codes (#2215, Surelog #4822).
entity vhdl_char_enum_string_const is
  port ( s : in bit;
         i : in integer range 0 to 2;
         z1, z2, z3, z4 : out boolean );
end entity;
architecture rtl of vhdl_char_enum_string_const is
  type t_abc is ('a', 'b', 'c');
  type t_abc_vec is array (natural range <>) of t_abc;
  constant f : t_abc_vec(1 to 3) := "abc";
  signal v : t_abc_vec(1 to 3);
begin
  v <= ('a', 'b', 'c') when s = '1' else ('c', 'b', 'a');
  z1 <= f(i + 1) = 'b';            -- true for i = 1 only
  z2 <= v = "abc";                 -- s = '1'
  z3 <= v(i + 1) = f(i + 1);       -- s = '1' or i = 1
  -- constant indices, folded by Surelog: z4 = (s = '1')
  z4 <= s = '1' and f(1) = 'a' and f(2) = 'b' and f(3) = 'c';
end architecture;
