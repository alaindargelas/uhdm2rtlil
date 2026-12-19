-- Signals declared in a BLOCK statement keep their initial values
-- (GhdlSynth issue2177 vlm5030_gl's rstdel_block power-on counter, #2027):
-- `porcnt` starts at all ones and counts down, `npor` rises when it is 0.
-- The entity also instantiates a sub-entity: a child imported while the
-- parent is clobbered the parent's record of which signals the source
-- assigns, which is what dropped the block signals' initial values.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_block_signal_init_sub is
  port (clk : in std_logic; d : in std_logic; q : out std_logic);
end;
architecture rtl of vhdl_block_signal_init_sub is
  signal r : std_logic := '1';
begin
  process (clk) begin
    if rising_edge(clk) then r <= d; end if;
  end process;
  q <= r;
end;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity vhdl_block_signal_init is
  port (clk  : in  std_logic;
        d    : in  std_logic;
        tst4 : out std_logic;
        cnt  : out std_logic_vector(3 downto 0);
        q    : out std_logic);
end;
architecture rtl of vhdl_block_signal_init is
begin
  rstdel_block : block
    signal porcnt : unsigned(3 downto 0) := (others => '1');
    signal npor   : std_logic := '0';
  begin
    por_p : process (clk)
    begin
      if rising_edge(clk) then
        if porcnt > 0 then
          porcnt <= porcnt - 1;
        end if;
        if porcnt = 0 then
          npor <= '1';
        end if;
      end if;
    end process;
    tst4 <= not npor;
    cnt  <= std_logic_vector(porcnt);
  end block;

  u_sub : entity work.vhdl_block_signal_init_sub port map (clk => clk, d => d, q => q);
end;
