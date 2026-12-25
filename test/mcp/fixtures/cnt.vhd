-- mcp_serve test fixture, VHDL: the design of cnt.sv -- `hole` is read and
-- never assigned (undriven), `spare` is never read (unused) -- a small RAM
-- and an asynchronous reset.  No multidriven signal: read_uhdm resolves or
-- refuses several drivers of a std_logic signal (#2211; t_load_errors
-- checks a refusal), and cnt.sv covers the multidriven tool.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vh_cnt is
  generic (W : natural := 4);
  port (clk, rst_n, en : in  std_logic;
        d              : in  std_logic_vector(W - 1 downto 0);
        spare          : in  std_logic;
        q              : out std_logic_vector(W - 1 downto 0);
        cnt            : out std_logic_vector(W - 1 downto 0);
        ovf            : out std_logic);
end entity;

architecture rtl of vh_cnt is
  signal cnt_r : unsigned(W - 1 downto 0);
  signal hole  : std_logic_vector(W - 1 downto 0);
begin
  process (clk, rst_n)
  begin
    if rst_n = '0' then
      cnt_r <= (others => '0');
    elsif rising_edge(clk) then
      if en = '1' then
        cnt_r <= cnt_r + 1;
      end if;
    end if;
  end process;
  process (clk)
  begin
    if rising_edge(clk) then
      q <= d xor hole;
    end if;
  end process;
  cnt <= std_logic_vector(cnt_r);
  -- (W - 1 downto 0 => '1'), not (others => '1'): issue #2178.
  ovf <= '1' when cnt_r = (W - 1 downto 0 => '1') else '0';
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vh_top is
  port (clk, rst_n, en, we, spare : in  std_logic;
        d, wa, ra                 : in  std_logic_vector(3 downto 0);
        wd                        : in  std_logic_vector(7 downto 0);
        q, cnt                    : out std_logic_vector(3 downto 0);
        rd                        : out std_logic_vector(7 downto 0);
        ovf                       : out std_logic);
end entity;

architecture rtl of vh_top is
  type mem_t is array (0 to 15) of std_logic_vector(7 downto 0);
  signal mem : mem_t;
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if we = '1' then
        mem(to_integer(unsigned(wa))) <= wd;
      end if;
    end if;
  end process;
  rd <= mem(to_integer(unsigned(ra)));
  u_cnt : entity work.vh_cnt generic map (W => 4)
    port map (clk => clk, rst_n => rst_n, en => en, d => d, spare => spare,
              q => q, cnt => cnt, ovf => ovf);
end architecture;
