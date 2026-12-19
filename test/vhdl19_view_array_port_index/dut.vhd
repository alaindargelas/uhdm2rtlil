-- An ARRAY mode-view port written element by element (#2184, GHDL
-- view01..03): `s_axis : view (axis_slave_view) of axis_rec_array(1 to 2)`
-- and `(2 downto 1)`.  The port's element wires were numbered from 0, so
-- `s_axis(1)` named the SECOND element and `s_axis(2)` nothing: element 2's
-- write was lost and element 1's landed on element 2.
library ieee;
use ieee.std_logic_1164.all;
package vhdl19_view_array_port_index_pkg is
  type axis_rec_type is record
    ready : std_logic;
    valid : std_logic;
    data  : std_logic_vector(7 downto 0);
  end record axis_rec_type;
  view axis_master_view of axis_rec_type is
    ready : in;
    valid : out;
    data  : out;
  end view axis_master_view;
  type axis_rec_array is array (natural range <>) of axis_rec_type;
  alias axis_slave_view is axis_master_view'converse;
end package;

library ieee;
use ieee.std_logic_1164.all;
use work.vhdl19_view_array_port_index_pkg.all;
entity vhdl19_view_array_port_index_up is
  port ( r : in std_logic_vector(1 to 2);
         s_axis : view (axis_slave_view) of axis_rec_array(1 to 2) );
end entity;
architecture rtl of vhdl19_view_array_port_index_up is
begin
  s_axis(1).ready <= r(1) and s_axis(1).valid and not s_axis(1).data(0);
  s_axis(2).ready <= r(2) xor s_axis(2).data(0) xor s_axis(2).valid;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use work.vhdl19_view_array_port_index_pkg.all;
entity vhdl19_view_array_port_index_dn is
  port ( r : in std_logic_vector(1 to 2);
         s_axis : view (axis_slave_view) of axis_rec_array(2 downto 1) );
end entity;
architecture rtl of vhdl19_view_array_port_index_dn is
begin
  s_axis(1).ready <= r(1) and s_axis(1).valid and not s_axis(1).data(0);
  s_axis(2).ready <= r(2) xor s_axis(2).data(0) xor s_axis(2).valid;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use work.vhdl19_view_array_port_index_pkg.all;
entity vhdl19_view_array_port_index is
  port ( r : in std_logic_vector(1 to 2);
         valid : in std_logic_vector(1 to 2);
         d0 : in std_logic_vector(1 to 2);
         ready_o : out std_logic_vector(0 to 3) );
end entity;
architecture rtl of vhdl19_view_array_port_index is
  signal b : axis_rec_array(1 to 2);
  signal c : axis_rec_array(2 downto 1);
begin
  b(1).valid <= valid(1);  b(2).valid <= valid(2);
  b(1).data <= "0000000" & d0(1);  b(2).data <= "0000000" & d0(2);
  c(1).valid <= valid(1);  c(2).valid <= valid(2);
  c(1).data <= "0000000" & d0(1);  c(2).data <= "0000000" & d0(2);
  u2 : entity work.vhdl19_view_array_port_index_up port map (r => r, s_axis => b);
  u3 : entity work.vhdl19_view_array_port_index_dn port map (r => r, s_axis => c);
  ready_o <= (b(1).ready, b(2).ready, c(1).ready, c(2).ready);
end architecture;
