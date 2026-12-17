-- A labelled `next rows` / `exit rows` inside the inner loop names the OUTER
-- loop (#2151): it ends the inner loop and skips (next) or ends (exit) the
-- outer one.  It acted on the inner loop, so `n` always counted every row.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_labelled_next_exit_outer is
  port (m          : in  std_logic_vector(5 downto 0);
        clean      : out unsigned(1 downto 0);
        upto       : out unsigned(1 downto 0);
        cells      : out unsigned(2 downto 0));
end entity;
architecture rtl of vhdl_labelled_next_exit_outer is
begin
  -- rows whose cells are all '0'
  p_next : process (all)
    variable n : natural range 0 to 3;
  begin
    n := 0;
    rows : for r in 0 to 2 loop
      cols : for c in 0 to 1 loop
        next rows when m(r * 2 + c) = '1';
      end loop cols;
      n := n + 1;
    end loop rows;
    clean <= to_unsigned(n, 2);
  end process;

  -- rows before the first row holding a '1', and the cells visited
  p_exit : process (all)
    variable n : natural range 0 to 3;
    variable k : natural range 0 to 6;
  begin
    n := 0;
    k := 0;
    rows : for r in 0 to 2 loop
      cols : for c in 0 to 1 loop
        k := k + 1;
        exit rows when m(r * 2 + c) = '1';
      end loop cols;
      n := n + 1;
    end loop rows;
    upto <= to_unsigned(n, 2);
    cells <= to_unsigned(k, 3);
  end process;
end architecture;
