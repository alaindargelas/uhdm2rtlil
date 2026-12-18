-- A SHARED variable of a protected type used by ONE process (#2252) is that
-- process's state: its members become registers, like a process variable's.
library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
package pk is
  type acc_t is protected
    procedure add (v : unsigned(7 downto 0));
    impure function get return unsigned;
  end protected;
end package;
package body pk is
  type acc_t is protected body
    variable sum : unsigned(7 downto 0) := (others => '0');
    procedure add (v : unsigned(7 downto 0)) is begin sum := sum + v; end procedure;
    impure function get return unsigned is begin return sum; end function;
  end protected body;
end package body;
library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
use work.pk.all;
entity vhdl_shared_protected_one_process is port (clk : in std_logic; d : in unsigned(7 downto 0); q : out unsigned(7 downto 0)); end entity;
architecture rtl of vhdl_shared_protected_one_process is
  shared variable acc : acc_t;
begin
  process (clk) begin
    if rising_edge(clk) then
      acc.add(d);
      q <= acc.get;
    end if;
  end process;
end architecture;
