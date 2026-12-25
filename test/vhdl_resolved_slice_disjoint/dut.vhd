-- Concurrent drivers of DISJOINT parts of a resolved std_logic_vector: two
-- slices, a generate copy per bit, an aggregate target, a process and a
-- child's out port, each bit with one driver.  Read as before; values from
-- nvc 1.23.1 (test_structural.ys).
library ieee; use ieee.std_logic_1164.all;
entity vhdl_resolved_slice_disjoint_sub is
  port (i : in std_logic_vector(1 downto 0); o : out std_logic_vector(1 downto 0));
end;
architecture a of vhdl_resolved_slice_disjoint_sub is
begin
  o <= i xor "01";
end;

library ieee; use ieee.std_logic_1164.all;
entity vhdl_resolved_slice_disjoint is
  port (b : in std_logic_vector(7 downto 0);
        y : out std_logic_vector(9 downto 0));
end;
architecture a of vhdl_resolved_slice_disjoint is
  signal s : std_logic_vector(9 downto 0);
begin
  s(9 downto 8) <= "10";
  g: for i in 0 to 1 generate
    s(i + 6) <= not b(i + 6);
  end generate;
  (s(5), s(4)) <= b(5 downto 4);
  process (b) begin
    s(3 downto 2) <= b(3 downto 2) and b(1 downto 0);
  end process;
  x: entity work.vhdl_resolved_slice_disjoint_sub port map (i => b(1 downto 0), o => s(1 downto 0));
  y <= s;
end;
