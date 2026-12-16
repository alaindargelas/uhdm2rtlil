-- A procedure-LOCAL variable with a declaration initializer starts every
-- call at that value (#2140).  It was never initialised: `acc := acc xor
-- v(0)` read an undriven temp and the out parameter was missing.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_proc_local_var_init is
  port (v : in  std_logic_vector(3 downto 0);
        p : out std_logic;       -- '1' xor v(0)
        q : out std_logic_vector(3 downto 0);  -- v xor "1010"
        s : out unsigned(3 downto 0));  -- 5 + v, two calls
end entity;
architecture rtl of vhdl_proc_local_var_init is
  procedure par(v : in std_logic_vector; p : out std_logic) is
    variable acc : std_logic := '1';
  begin
    acc := acc xor v(0);
    p := acc;
  end procedure;
  procedure mask(v : in std_logic_vector(3 downto 0); r : out std_logic_vector(3 downto 0)) is
    variable m : std_logic_vector(3 downto 0) := "1010";
  begin
    if v(3) = '1' then
      m := m xor v;          -- read in an arm
    else
      m := v xor m;
    end if;
    r := m;
  end procedure;
  procedure add5(v : in unsigned; r : out unsigned) is
    variable base : unsigned(3 downto 0) := to_unsigned(5, 4);
  begin
    base := base + v;
    r := base;
  end procedure;
begin
  process (all)
    variable t1 : std_logic;
    variable t2 : std_logic_vector(3 downto 0);
    variable r1, r2 : unsigned(3 downto 0);
  begin
    par(v, t1);
    mask(v, t2);
    add5(unsigned(v), r1);
    add5(r1, r2);         -- second call starts again at 5
    p <= t1;
    q <= t2;
    s <= r2 - 5;
  end process;
end architecture;
