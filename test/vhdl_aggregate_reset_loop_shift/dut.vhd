-- A whole-array aggregate reset beside element writes in a for loop
-- (#2121).  The reset gives ONE temp over every element; the loop's
-- `s(k) <= s(k-1)` wrote the element wires themselves, so s(1) and s(2)
-- were driven by the flops AND by the process: multiple drivers, q constant.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_aggregate_reset_loop_shift is
  generic (W : integer := 4;
           DEPTH : integer := 3);
  port (clk : in std_logic;
        rst : in std_logic;
        d : in std_logic_vector(W-1 downto 0);
        q : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of vhdl_aggregate_reset_loop_shift is
  type arr_t is array (0 to DEPTH-1) of std_logic_vector(W-1 downto 0);
  signal s : arr_t;
begin
  process (clk) begin
    if rising_edge(clk) then
      if rst = '1' then
        s <= (others => (others => '0'));
      else
        s(0) <= d;
        for k in 1 to DEPTH-1 loop s(k) <= s(k-1); end loop;
      end if;
    end if;
  end process;
  q <= s(DEPTH-1);
end architecture;
