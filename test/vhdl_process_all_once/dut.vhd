-- #2247: a `process (all)` that reads no signal has an empty sensitivity
-- set: it runs once at initialization and never resumes, so a variable it
-- reads before writing starts at its initial value and the signals it
-- assigns keep that one result.  Lowered as a combinational process, the
-- variable's first read was the process's own final value: a combinational
-- loop (1024 dividers in NvcRegressCob issue206, 45 GB in `check`).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vhdl_process_all_once is
  port (a  : in  unsigned(15 downto 0);
        b  : in  unsigned(7 downto 0);
        o1 : out unsigned(15 downto 0);
        o2 : out unsigned(7 downto 0);
        o3 : out unsigned(7 downto 0));
end entity;

architecture rtl of vhdl_process_all_once is
  signal c1 : unsigned(15 downto 0);
  signal c2 : unsigned(7 downto 0);
begin
  -- Read before written, from a literal initial value.
  once1 : process (all)
    variable u : unsigned(15 downto 0) := x"F3C5";
  begin
    for i in 0 to 2 loop
      u := u / 3;
    end loop;
    c1 <= u;
  end process;

  -- From an aggregate initial value.
  once2 : process (all)
    variable v : unsigned(7 downto 0) := (others => '1');
  begin
    for i in 0 to 4 loop
      v := v - i;
    end loop;
    c2 <= v;
  end process;

  -- A process (all) that IS sensitive keeps the ordinary lowering.
  comb : process (all)
    variable t : unsigned(7 downto 0);
  begin
    t := b + 1;
    o3 <= t xor c2;
  end process;

  o1 <= c1 xor a;
  o2 <= c2 xor b;
end architecture;
