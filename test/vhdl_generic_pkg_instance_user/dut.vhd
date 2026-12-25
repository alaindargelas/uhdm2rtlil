-- A function of a USER generic package instance reads like any other
-- function: only the instances of IEEE's float / fixed generic packages are
-- refused (twin of vhdl_float_generic_instance_refused, #2284).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
package gen_ops is
  generic (K : natural);
  function addk(x : unsigned) return unsigned;
end package;
package body gen_ops is
  function addk(x : unsigned) return unsigned is
  begin
    return x + K;
  end function;
end package body;

library ieee;
package ops5 is new work.gen_ops generic map (K => 5);

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_generic_pkg_instance_user is
  port (a : in  std_logic_vector(7 downto 0);
        y : out std_logic_vector(7 downto 0));
end entity;
architecture rtl of vhdl_generic_pkg_instance_user is
  use work.ops5.all;
begin
  y <= std_logic_vector(addk(unsigned(a)));
end architecture;
