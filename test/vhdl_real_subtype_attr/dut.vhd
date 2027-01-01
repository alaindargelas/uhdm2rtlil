-- 'left / 'right / 'high / 'low of a REAL subtype and of a floating type
-- (Surelog #5015/#5016 keep their ranges) fold exactly: each bit of y is
-- a(k) where its comparison holds and not a(k) where it does not.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_real_subtype_attr is
  port (a : in std_logic_vector(7 downto 0);
        y : out std_logic_vector(7 downto 0));
end vhdl_real_subtype_attr;

architecture rtl of vhdl_real_subtype_attr is
  subtype rs is real range 20.0 downto 0.0;
  subtype rs2 is rs range 10.0 downto 1.0;
  subtype rsa is rs;                       -- no range of its own: rs's
  type ft is range -1.5 to 2.5;
begin
  y(0) <= a(0) when rs'left = 20.0 else not a(0);  -- 1
  y(1) <= a(1) when rs'low = 0.0 else not a(1);  -- 1
  y(2) <= a(2) when rs2'high = 20.0 else not a(2);  -- 0
  y(3) <= a(3) when ft'right = 2.5 else not a(3);  -- 1
  y(4) <= a(4) when ft'left > 0.0 else not a(4);  -- 0
  y(5) <= a(5) when rsa'right = 0.0 else not a(5);  -- 1
  y(6) <= a(6) when real'right > 1.0e308 else not a(6);  -- 1
  y(7) <= a(7) when ft'high < 2.0 else not a(7);  -- 0
end rtl;
