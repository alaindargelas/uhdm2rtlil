-- Two processes reach one shared protected variable through an architecture
-- procedure (#2252): one object shared by two processes is refused.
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
entity vhdl_shared_protected_two_procs_via_proc is port (clk : in std_logic; d, e : in unsigned(7 downto 0); q : out unsigned(7 downto 0)); end entity;
architecture rtl of vhdl_shared_protected_two_procs_via_proc is
  shared variable acc : acc_t;
  procedure bump (v : unsigned(7 downto 0)) is begin acc.add(v); end procedure;
begin
  process (clk) begin
    if rising_edge(clk) then bump(d); q <= acc.get; end if;
  end process;
  process (clk) begin
    if rising_edge(clk) then bump(e); end if;
  end process;
end architecture;
