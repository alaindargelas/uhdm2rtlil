-- VHDL initial values of signals only PARTLY written (#2132): a bit, an
-- array element or a record field no statement assigns keeps its initial
-- value; a written one starts from it.
library ieee;
use ieee.std_logic_1164.all;

entity vhdl_signal_init_partial is
  port (clk : in std_logic;
        d   : in std_logic_vector(1 downto 0);
        q   : out std_logic_vector(1 downto 0);
        p   : out std_logic_vector(1 downto 0);
        r   : out std_logic_vector(1 downto 0));
end entity;

architecture rtl of vhdl_signal_init_partial is
  type arr_t is array (0 to 1) of std_logic_vector(1 downto 0);
  type rec_t is record a : std_logic; b : std_logic; end record;
  type rarr_t is array (0 to 1) of rec_t;
  signal v  : std_logic_vector(1 downto 0) := "01";
  signal s  : arr_t := ("10", "01");
  signal rr : rarr_t := (others => (a => '0', b => '1'));
begin
  process (clk)
  begin
    if rising_edge(clk) then
      v(1)    <= d(0);
      s(0)    <= d;
      rr(0).a <= d(1);
    end if;
  end process;
  q <= v xor d;
  p <= s(0) xor s(1);
  r <= (rr(0).a & rr(0).b) xor (d(0) & d(1));
end architecture;
