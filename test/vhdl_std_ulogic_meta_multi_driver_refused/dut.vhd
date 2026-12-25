-- A resolved signal with two drivers whose value is also compared with a
-- std_ulogic metavalue: both are refused, and the read reports one
-- refusal, always the same one -- the resolved drivers, checked when the
-- architecture is built; the metavalue refusal is raised only after the
-- whole design is built, when nothing else refused it.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_std_ulogic_meta_multi_driver_refused is
  port (a, b : in std_logic; o : out std_logic);
end entity;
architecture rtl of vhdl_std_ulogic_meta_multi_driver_refused is
  signal s : std_logic;
begin
  s <= a;
  s <= b;
  process (s) begin
    if s = 'X' then o <= '1'; else o <= '0'; end if;
  end process;
end architecture;
