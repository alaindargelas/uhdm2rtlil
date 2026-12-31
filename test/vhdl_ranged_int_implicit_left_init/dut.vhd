-- A VHDL object declared without an initial value starts at T'left
-- (LRM 6.4.2.3): 1 for "range 1 to 2", 9 for "range 9 downto 3".  Each
-- one here is a register that holds its value until en = '1', so before
-- the first enabled edge each output reads its implicit initial value.
-- read_uhdm gave the ranged registers no \init: they started at 0 (#2570,
-- GhdlSynthCob synth33 int_test).
-- nvc 1.23.1, see test_structural.ys for the values.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_ranged_int_implicit_left_init is
  port (clk, en : in std_logic;
        d       : in std_logic;
        o_port  : out integer range 9 downto 3;   -- an out port, descending
        o_sig   : out integer range 1 to 2;       -- from a ranged signal
        o_var   : out integer range 3 to 9);      -- from a process variable
end entity;
architecture rtl of vhdl_ranged_int_implicit_left_init is
  signal s : integer range 1 to 2;
begin
  process (clk) begin
    if rising_edge(clk) and en = '1' then
      if d = '1' then s <= 2; o_port <= 5; else s <= 1; o_port <= 4; end if;
    end if;
  end process;
  o_sig <= s;
  process (clk)
    variable v : integer range 3 to 9;
  begin
    if rising_edge(clk) then
      o_var <= v;   -- v's value before this edge
      if en = '1' then if d = '1' then v := 8; else v := 7; end if; end if;
    end if;
  end process;
end architecture;
