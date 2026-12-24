-- r has no initial value: until the first rising edge of clk it is 'U',
-- and check_1 is FALSE at time 0 in VHDL.  Folded as a 2-valued register,
-- r = 'U' would read FALSE and check_1 TRUE.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_std_ulogic_meta_uninit_reg_refused is port (clk, d : in std_logic; check_1 : out boolean); end;
architecture rtl of vhdl_std_ulogic_meta_uninit_reg_refused is
  signal r : std_logic;
begin
  process (clk) begin
    if rising_edge(clk) then r <= d; end if;
  end process;
  check_1 <= not (r = 'U');
end;
