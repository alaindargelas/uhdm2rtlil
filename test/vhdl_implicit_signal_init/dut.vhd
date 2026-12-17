-- A signal declared without an initial value starts at its type's implicit
-- one, T'left of every scalar (LRM 6.4.2.3, #2170), and one that nothing
-- assigns keeps it.  Each never-assigned signal below feeds an output; they
-- were undriven, so every output read X.  (An `integer range 3 to 9` signal
-- is not covered: Surelog lowers it to a bare 4-bit vector without its bounds.)
package vhdl_implicit_signal_init_p is
  type rec is record
    x : bit_vector(1 to 3);
    y : integer;
  end record;
  type rec_array is array (natural range <>) of rec;
  type state_t is (idle, run, done);
end package;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vhdl_implicit_signal_init_p.all;
entity vhdl_implicit_signal_init is
  port (a  : in  std_logic_vector(7 downto 0);
        y2 : out std_logic_vector(7 downto 0);
        y3 : out std_logic_vector(7 downto 0);
        y4 : out bit_vector(7 downto 0));
end entity;
architecture a of vhdl_implicit_signal_init is
  signal s  : rec_array(1 to 4);             -- (others => ("000", integer'low))
  signal st : state_t;                       -- idle
  signal t  : bit_vector(7 downto 0);        -- x"00"
begin
  y2 <= a when s(2).y = integer'low and s(3).x = "000" else not a;
  y3 <= std_logic_vector(unsigned(a) + 1) when st = idle else a;
  y4 <= to_bitvector(a) xor t;
end architecture;
