-- 'length of an unconstrained-array generic whose index type is an
-- ENUMERATION (#2310, Vhdl2019Cob nvc/vhdl4 check_4): `len <= C'length`
-- read 0.  Surelog now folds it (chipsalliance/Surelog#4749).  TRUE under
-- nvc 1.23.1.
package vhdl_generic_enum_index_length_p is
  type color is (red, green, blue, white);
  type bvc is array (color range <>) of bit;
  type tab_t is array (natural range <>) of bit_vector(3 downto 0);
end package;

use work.vhdl_generic_enum_index_length_p.all;
entity vhdl_generic_enum_index_length_sub is
  generic ( C : bvc; T : tab_t );
  port ( len, tlen : out natural );
end entity;
architecture a of vhdl_generic_enum_index_length_sub is
begin
  len <= C'length;
  tlen <= T'length;
end architecture;

use work.vhdl_generic_enum_index_length_p.all;
entity vhdl_generic_enum_index_length is
  port ( len : out natural; check_1, check_2 : out boolean );
end entity;
architecture a of vhdl_generic_enum_index_length is
  constant TAB : tab_t := (x"3", x"5", x"a", x"c", x"f");
  signal l, t : natural;
begin
  u: entity work.vhdl_generic_enum_index_length_sub
    generic map (C => "0101", T => TAB) port map (len => l, tlen => t);
  len <= l;
  check_1 <= l = 4;
  check_2 <= t = 5;
end architecture;
