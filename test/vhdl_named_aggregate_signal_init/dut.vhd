-- A signal's or variable's initial value given by a NAMED aggregate places
-- each choice at its index in the declared range: `(19 => '1', others =>
-- '0')` on std_logic_vector(0 to 21) has q(19) = '1'.  read_uhdm packed the
-- choices as record fields, '1' then '0', so every such vector started at
-- 2'b10 whatever the index or direction (#2567).  Ascending and descending
-- ranges, a range choice, two choices, a bit_vector and a process variable.
library ieee; use ieee.std_logic_1164.all;
entity vhdl_named_aggregate_signal_init is
  port (clk, d : in std_logic;
        y19, y20 : out std_logic;
        ka : out std_logic_vector(0 to 7); kd : out std_logic_vector(7 downto 0);
        kr : out std_logic_vector(1 to 8); kb : out bit_vector(5 downto 0);
        vo : out std_logic_vector(3 downto 0));
end;
architecture rtl of vhdl_named_aggregate_signal_init is
  signal q  : std_logic_vector(0 to 21) := (19 => '1', others => '0');
  signal sa : std_logic_vector(0 to 7) := (3 => '1', others => '0');
  signal sd : std_logic_vector(7 downto 0) := (6 => '1', 1 => '1', others => '0');
  signal sr : std_logic_vector(1 to 8) := (2 to 4 => '1', others => '0');
  signal sb : bit_vector(5 downto 0) := (4 => '1', others => '0');
begin
  process (clk) begin
    if rising_edge(clk) then q <= q(1 to 21) & d; end if;
  end process;
  process (clk)
    variable v : std_logic_vector(3 downto 0) := (2 => '1', others => '0');
  begin
    if rising_edge(clk) then v := v(2 downto 0) & d; end if;
    vo <= v;
  end process;
  y19 <= q(19);
  y20 <= q(20);
  ka <= sa; kd <= sd; kr <= sr; kb <= sb;
end;
