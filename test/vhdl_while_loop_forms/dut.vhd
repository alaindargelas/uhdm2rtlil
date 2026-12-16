-- VHDL while loops (#2149): a DOWN-counting loop over an integer variable
-- (`while i >= 0 loop ... i := i - 1`) in a process, and any while loop
-- inside a function -- up-counting, data-dependent (`while i >= 0 and
-- x(i) = '0'`) or left by `exit when`.  Each counts zero bits of v.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_while_loop_forms is
  port (v                  : in  std_logic_vector(3 downto 0);
        zp, zf, lzf, lze   : out unsigned(2 downto 0));
end entity;
architecture rtl of vhdl_while_loop_forms is
  -- up-counting, in a function: every zero bit
  function zeros(x : std_logic_vector(3 downto 0)) return natural is
    variable i : integer;
    variable n : natural;
  begin
    i := 0;
    n := 0;
    while i < 4 loop
      if x(i) = '0' then n := n + 1; end if;
      i := i + 1;
    end loop;
    return n;
  end function;
  -- data-dependent condition, down-counting: leading zeros
  function clz(x : std_logic_vector(3 downto 0)) return natural is
    variable i : integer;
    variable n : natural;
  begin
    i := 3;
    n := 0;
    while i >= 0 and x(i) = '0' loop
      n := n + 1;
      i := i - 1;
    end loop;
    return n;
  end function;
  -- leading zeros again, left by exit when
  function clz_exit(x : std_logic_vector(3 downto 0)) return natural is
    variable i : integer;
    variable n : natural;
  begin
    i := 3;
    n := 0;
    while i >= 0 loop
      exit when x(i) = '1';
      n := n + 1;
      i := i - 1;
    end loop;
    return n;
  end function;
begin
  -- down-counting, in a process: every zero bit
  process (all)
    variable i : integer;
    variable n : natural;
  begin
    i := 3;
    n := 0;
    while i >= 0 loop
      if v(i) = '0' then n := n + 1; end if;
      i := i - 1;
    end loop;
    zp <= to_unsigned(n, 3);
  end process;
  zf  <= to_unsigned(zeros(v), 3);
  lzf <= to_unsigned(clz(v), 3);
  lze <= to_unsigned(clz_exit(v), 3);
end architecture;
