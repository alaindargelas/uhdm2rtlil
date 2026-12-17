-- mcp_serve test fixture, mixed: a VHDL top over the SystemVerilog sv_cnt
-- (cnt.sv), with a small RAM.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mx_vhdl_top is
  port (clk, rst_n, en, spare, we : in  std_logic;
        d, wa, ra                 : in  std_logic_vector(3 downto 0);
        q, cnt, rd                : out std_logic_vector(3 downto 0);
        ovf, par                  : out std_logic);
end entity;

architecture rtl of mx_vhdl_top is
  component sv_cnt is
    generic (W : integer := 4);
    port (clk, rst_n, en : in  std_logic;
          d              : in  std_logic_vector(W - 1 downto 0);
          spare          : in  std_logic;
          q, cnt         : out std_logic_vector(W - 1 downto 0);
          ovf            : out std_logic);
  end component;
  type mem_t is array (0 to 15) of std_logic_vector(3 downto 0);
  signal mem : mem_t;
  signal c   : std_logic_vector(3 downto 0);
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if we = '1' then
        mem(to_integer(unsigned(wa))) <= d;
      end if;
    end if;
  end process;
  rd <= mem(to_integer(unsigned(ra)));
  u_sv : sv_cnt generic map (W => 4)
    port map (clk => clk, rst_n => rst_n, en => en, d => d, spare => spare,
              q => q, cnt => c, ovf => ovf);
  cnt <= c;
  par <= c(0) xor c(1) xor c(2) xor c(3);
end architecture;
