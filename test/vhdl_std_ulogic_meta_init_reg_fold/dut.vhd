-- r starts at '0' and only ever takes not r; v is a variable written
-- before it is read; c is a constant.  None of them ever holds a metavalue,
-- time 0 included, so r = 'U' and Is_X(r) are FALSE, as IEEE 1076.6 and
-- ghdl --synth read them.  nvc 1.23.1: every check is TRUE, at time 0 too.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_std_ulogic_meta_init_reg_fold is
  port (clk : in std_logic; check_1, check_2, check_3, check_4 : out boolean);
end;
architecture rtl of vhdl_std_ulogic_meta_init_reg_fold is
  signal r : std_logic := '0';
  signal q : std_logic_vector(1 downto 0) := "01";
begin
  process (clk) begin
    if rising_edge(clk) then r <= not r; q <= q(0) & q(1); end if;
  end process;
  check_1 <= not (r = 'U') and r /= 'X';
  check_2 <= not is_x(r) and not is_x(q);
  check_3 <= q /= "0Z";
  process (r) is
    variable v : std_logic;
  begin
    v := not r;
    check_4 <= v /= 'U';
  end process;
end;
