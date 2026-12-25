-- An operator of a package instantiated from IEEE's float_generic_pkg
-- (`float16_pkg is new ieee.float_generic_pkg`, GhdlSynth issue3194, #2284).
-- The instance lives in work, so its "+" is work@float16_pkg."+", but its
-- body is float_generic_pkg's; the reader does not inline those bodies, so
-- the call is refused by name, as ieee.float_pkg's are.
library ieee;
package fixed16_pkg is new ieee.fixed_generic_pkg
  generic map (
    fixed_round_style    => ieee.fixed_float_types.fixed_truncate,
    fixed_overflow_style => ieee.fixed_float_types.fixed_saturate,
    fixed_guard_bits     => 1,
    no_warning           => false
  );

library ieee;
package float16_pkg is new ieee.float_generic_pkg
  generic map (
    float_exponent_width => 5,
    float_fraction_width => 10,
    float_round_style    => ieee.fixed_float_types.round_zero,
    float_denormalize    => true,
    float_check_error    => false,
    float_guard_bits     => 2,
    no_warning           => false,
    fixed_pkg            => work.fixed16_pkg
  );

library ieee;
use ieee.std_logic_1164.all;

entity vhdl_float_generic_instance_refused is
  port (a, b : in  std_logic_vector(15 downto 0);
        y    : out std_logic_vector(15 downto 0));
end entity;

architecture rtl of vhdl_float_generic_instance_refused is
  use work.float16_pkg.all;
begin
  y <= to_slv(to_float(a) + to_float(b));
end architecture;
