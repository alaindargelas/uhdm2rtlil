-- A clock-wrapping function of the design (GhdlSynth issue2177's
-- clock_functions_pack): `rising_edge` / `falling_edge` overloaded on a
-- record clock, each body ONE `return` of the IEEE edge of a field ANDed
-- with an enable field.  The call is the edge of the field, the rest a
-- load enable (#2027).
library ieee;
use ieee.std_logic_1164.all;
package vhdl_edge_user_fn_record_clock_pkg is
  type r_clk is record
    base : std_logic;
    rise : std_logic;
    fall : std_logic;
  end record;
  function rising_edge(signal clk : r_clk) return boolean;
  function falling_edge(signal clk : r_clk) return boolean;
end;
package body vhdl_edge_user_fn_record_clock_pkg is
  function rising_edge(signal clk : r_clk) return boolean is
  begin
    return rising_edge(clk.base) and clk.rise = '1';
  end;
  -- the falling clock enable, still on the RISING edge of the base clock
  function falling_edge(signal clk : r_clk) return boolean is
  begin
    return rising_edge(clk.base) and clk.fall = '1';
  end;
end;

library ieee;
use ieee.std_logic_1164.all;
use work.vhdl_edge_user_fn_record_clock_pkg.all;
entity vhdl_edge_user_fn_record_clock is
  port (clk  : in  std_logic;
        rise : in  std_logic;
        fall : in  std_logic;
        rst  : in  std_logic;
        arst : in  std_logic;
        d    : in  std_logic_vector(3 downto 0);
        q1   : out std_logic_vector(3 downto 0);
        q2   : out std_logic_vector(3 downto 0);
        q3   : out std_logic_vector(3 downto 0));
end;
architecture rtl of vhdl_edge_user_fn_record_clock is
  signal c : r_clk;
begin
  c <= (base => clk, rise => rise, fall => fall);

  -- synchronous reset under the enabled edge
  p1 : process (c)
  begin
    if rising_edge(c) then
      if rst = '1' then
        q1 <= (others => '0');
      else
        q1 <= d;
      end if;
    end if;
  end process;

  -- the other overload, ANDed with one more term
  p2 : process (c)
  begin
    if falling_edge(c) and d(0) = '1' then
      q2 <= not d;
    end if;
  end process;

  -- an asynchronous reset arm before the user edge
  p3 : process (c, arst)
  begin
    if arst = '1' then
      q3 <= "1010";
    elsif rising_edge(c) then
      q3 <= d xor "0110";
    end if;
  end process;
end;
