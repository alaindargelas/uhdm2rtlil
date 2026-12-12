-- VHDL concurrent procedure calls (LRM 11.4): each is the process
-- `process (<signals read>) begin p(...); end process;`.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_concurrent_proc_call is
  port (a, b, c : in std_logic;
        x, y, z : out std_logic);
end entity;

architecture rtl of vhdl_concurrent_proc_call is
  procedure and2 (signal i0, i1 : in std_logic; signal o : out std_logic) is
  begin
    o <= i0 and i1;
  end procedure;

  procedure xor_const (signal i0 : in std_logic; k : in std_logic; signal o : out std_logic) is
  begin
    o <= i0 xor k;
  end procedure;
begin
  -- labeled
  u_and : and2(a, b, x);
  -- unlabeled
  xor_const(c, '1', y);
  -- a constant actual beside a signal one
  u_xor : xor_const(i0 => a, k => '0', o => z);
end architecture;
