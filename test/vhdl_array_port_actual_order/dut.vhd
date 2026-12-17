-- An ascending array port reads its actual in element order (#2221) when
-- the actual is a top-level port passed straight through, or when the
-- formal is associated in pieces.  Both read it reversed.  Each instance
-- outputs d(0) & d(1) & d(2).
package vhdl_array_port_actual_order_p is
  type arr is array (0 to 2) of bit_vector(7 downto 0);
end package;

use work.vhdl_array_port_actual_order_p.all;
entity vhdl_array_port_actual_order_sub is
  port (d : in arr; y0 : out bit_vector(23 downto 0));
end entity;
architecture a of vhdl_array_port_actual_order_sub is
begin
  y0 <= d(0) & d(1) & d(2);   -- element order, left first
end architecture;

use work.vhdl_array_port_actual_order_p.all;
entity vhdl_array_port_actual_order is
  port (di            : in  arr;
        in0, in1, in2 : in  bit_vector(7 downto 0);
        y1, y2, y3    : out bit_vector(23 downto 0));
end entity;
architecture a of vhdl_array_port_actual_order is
  signal s : arr;
begin
  s <= (in0, in1, in2);
  u1 : entity work.vhdl_array_port_actual_order_sub port map (d => di, y0 => y1);
  u2 : entity work.vhdl_array_port_actual_order_sub
         port map (d(0) => s(0), d(1 to 2) => s(1 to 2), y0 => y2);
  u3 : entity work.vhdl_array_port_actual_order_sub port map (d => s, y0 => y3);
end architecture;
