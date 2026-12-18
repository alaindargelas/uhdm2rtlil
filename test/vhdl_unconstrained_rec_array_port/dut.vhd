-- An UNCONSTRAINED ARRAY port (`s : in rec_array`, an array (natural range
-- <>) of records) and an unconstrained `bit_vector` port take their ranges
-- from the actual (#2212): the sub-entities measured one element / one bit,
-- so `s(s'high)`, `s'length` and `b(b'high)` read the wrong element.
package vhdl_unconstrained_rec_array_port_p is
  type rec_t is record
    valid : bit;
    data  : bit_vector(7 downto 0);
  end record;
  type rec_array is array (natural range <>) of rec_t;
end package;

use work.vhdl_unconstrained_rec_array_port_p.all;
library ieee;
use ieee.numeric_bit.all;
entity vhdl_unconstrained_rec_array_port_sub is
  port (s : in rec_array;
        d0, d1, dh : out bit_vector(7 downto 0);
        v : out bit_vector(3 downto 0));
end entity;
architecture a of vhdl_unconstrained_rec_array_port_sub is
begin
  d0 <= s(0).data;
  d1 <= s(1).data;
  dh <= s(s'high).data xor bit_vector(to_unsigned(s'length, 8));
  v(0) <= s(s'low).valid;
  v(1) <= s(1).valid;
  v(2) <= s(2).valid;
  v(3) <= s(s'high).valid;
end architecture;

entity vhdl_unconstrained_rec_array_port_bv is
  port (b : in bit_vector; y : out bit_vector(1 downto 0));
end entity;
architecture a of vhdl_unconstrained_rec_array_port_bv is
begin
  y(0) <= b(b'low) xor b(b'high);
  y(1) <= b(b'low + 1) and b(b'high - 1);
end architecture;

use work.vhdl_unconstrained_rec_array_port_p.all;
entity vhdl_unconstrained_rec_array_port is
  port (x0, x1, x3 : in bit_vector(7 downto 0);
        va : in bit_vector(3 downto 0);
        b  : in bit_vector(5 downto 2);
        d0, d1, dh : out bit_vector(7 downto 0);
        v : out bit_vector(3 downto 0);
        y : out bit_vector(1 downto 0));
end entity;
architecture a of vhdl_unconstrained_rec_array_port is
  signal c : rec_array(3 downto 0);
begin
  g : for i in c'range generate
    c(i).valid <= va(i);
  end generate;
  c(0).data <= x0;
  c(1).data <= x1;
  c(2).data <= x0 xor x1;
  c(3).data <= x3;
  u : entity work.vhdl_unconstrained_rec_array_port_sub
    port map (s => c, d0 => d0, d1 => d1, dh => dh, v => v);
  ub : entity work.vhdl_unconstrained_rec_array_port_bv port map (b => b, y => y);
end architecture;
