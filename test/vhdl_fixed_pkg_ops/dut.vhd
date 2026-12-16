-- IEEE fixed_pkg arithmetic (#2106): operands aligned at the binary point,
-- fixed_pkg result ranges, to_sfixed of a std_logic_vector (bits) and of
-- a SIGNED (value), and resize with fixed_wrap / fixed_truncate, including
-- sign extension.  The package bodies, inlined, read every output as 0.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.fixed_float_types.all;
use ieee.fixed_pkg.all;

entity vhdl_fixed_pkg_ops is
  port (a : in  std_logic_vector(3 downto 0);   -- sfixed(1 downto -2)
        b : in  std_logic_vector(4 downto 0);   -- sfixed(3 downto -1)
        c : in  signed(2 downto 0);             -- an integer value
        u : in  std_logic_vector(3 downto 0);   -- ufixed(2 downto -1)
        v : in  std_logic_vector(2 downto 0);   -- ufixed(1 downto -1)
        s : out std_logic_vector(6 downto 0);   -- a + b : sfixed(4 downto -2)
        d : out std_logic_vector(6 downto 0);   -- b - a : sfixed(4 downto -2)
        e : out std_logic_vector(5 downto 0);   -- to_sfixed(c, 2, -2) + a : (3 downto -2)
        w : out std_logic_vector(5 downto 0);   -- resize(a, 3, -2), sign-extended
        t : out std_logic_vector(2 downto 0);   -- resize(b, 1, -1), wrapped
        m : out std_logic_vector(6 downto 0));  -- u * v : ufixed(4 downto -2)
end entity;

architecture rtl of vhdl_fixed_pkg_ops is
  signal fa : sfixed(1 downto -2);
  signal fb : sfixed(3 downto -1);
  signal fu : ufixed(2 downto -1);
  signal fv : ufixed(1 downto -1);
begin
  fa <= to_sfixed(a, 1, -2);
  fb <= to_sfixed(b, 3, -1);
  fu <= to_ufixed(u, 2, -1);
  fv <= to_ufixed(v, 1, -1);
  s <= to_slv(fa + fb);
  d <= to_slv(fb - fa);
  e <= to_slv(to_sfixed(c, 2, -2) + fa);
  w <= to_slv(resize(fa, 3, -2, fixed_wrap, fixed_truncate));
  t <= to_slv(resize(fb, 1, -1, fixed_wrap, fixed_truncate));
  m <= to_slv(fu * fv);
end architecture;
