-- A loop-carried local variable of an inlined PROCEDURE keeps every
-- iteration's write (#2143): a ripple-carry adder's carry and a parity
-- accumulator over an unconstrained formal.  The first iteration's write
-- was lost (parity of "1111" read 1; 01 + 01 read 00).
library ieee;
use ieee.std_logic_1164.all;
entity vhdl_proc_loop_carried is
  port (x, y : in  std_logic_vector(1 downto 0);
        v    : in  std_logic_vector(3 downto 0);
        s    : out std_logic_vector(1 downto 0);
        co   : out std_logic;
        p    : out std_logic);
end entity;
architecture rtl of vhdl_proc_loop_carried is
  procedure add2(a, b : in std_logic_vector(1 downto 0);
                 sum : out std_logic_vector(1 downto 0); cout : out std_logic) is
    variable c : std_logic;
  begin
    c := '0';
    for i in 0 to 1 loop
      sum(i) := a(i) xor b(i) xor c;
      c := (a(i) and b(i)) or (c and (a(i) xor b(i)));
    end loop;
    cout := c;
  end procedure;
  procedure par(v : in std_logic_vector; p : out std_logic) is
    variable acc : std_logic;
  begin
    acc := '0';
    for i in v'range loop
      acc := acc xor v(i);
    end loop;
    p := acc;
  end procedure;
begin
  process (all)
    variable ts : std_logic_vector(1 downto 0);
    variable tc, tp : std_logic;
  begin
    add2(x, y, ts, tc);
    par(v, tp);
    s <= ts;
    co <= tc;
    p <= tp;
  end process;
end architecture;
