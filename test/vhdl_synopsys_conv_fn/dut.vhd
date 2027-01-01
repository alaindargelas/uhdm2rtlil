-- The Synopsys conversions (std_logic_arith's CONV_SIGNED, CONV_UNSIGNED,
-- CONV_INTEGER, CONV_STD_LOGIC_VECTOR) called from the body of a function
-- that a process run once evaluates at compile time (#2576).  Their own
-- bodies (CONV_SIGNED's MAKE_BINARY table lookup, `rtype'(others => ...)`
-- of a subtype sized by SIZE) are not interpreted: the reader models them
-- by the bound overload, as on the import path.  Every check holds (nvc
-- 1.23.1), so y = a.
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;

entity vhdl_synopsys_conv_fn is
  port (a : in  std_logic_vector(5 downto 0);
        y : out std_logic_vector(5 downto 0));
end entity;

architecture rtl of vhdl_synopsys_conv_fn is
  function ne5(x : signed) return boolean is begin return x /= 5; end;
  function wide(x : signed) return signed is begin return conv_signed(x, 6); end;
  function uwide(x : unsigned) return unsigned is begin return conv_unsigned(x, 6); end;
  function toint(x : signed) return integer is begin return conv_integer(x); end;
  function slv(x : integer) return std_logic_vector is begin return conv_std_logic_vector(x, 5); end;
  function narrow(x : unsigned) return signed is begin return conv_signed(x, 3); end;
  signal c : std_logic_vector(5 downto 0);
begin
  process (all) is
    variable s : signed(3 downto 0);
    variable u : unsigned(3 downto 0);
  begin
    c <= (others => '1');
    s := "1100"; u := "1100";
    if not ne5(s) then c(0) <= '0'; end if;
    if not (wide(s) = signed'("111100")) then c(1) <= '0'; end if;
    if not (uwide(u) = unsigned'("001100")) then c(2) <= '0'; end if;
    if not (toint(s) = -4) then c(3) <= '0'; end if;
    if not (slv(-3) = "11101") then c(4) <= '0'; end if;
    if not (narrow(u) = signed'("100")) then c(5) <= '0'; end if;
  end process;
  y <= a xor not c;
end architecture;
