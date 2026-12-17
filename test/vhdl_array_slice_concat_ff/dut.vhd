library ieee;
use ieee.std_logic_1164.all;

-- A clocked whole-array assignment from a slice concatenation: a shift
-- register of four bytes (#2164).
entity vhdl_array_slice_concat_ff is
  port (
    clk : in  std_logic;
    d   : in  std_logic_vector(7 downto 0);
    q0  : out std_logic_vector(7 downto 0);
    q1  : out std_logic_vector(7 downto 0);
    q3  : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of vhdl_array_slice_concat_ff is
  type reg_t is array (0 to 3) of std_logic_vector(7 downto 0);
  signal r : reg_t;
begin
  process (clk)
  begin
    if rising_edge(clk) then
      r <= r(1 to 3) & d;
    end if;
  end process;
  q0 <= r(0);
  q1 <= r(1);
  q3 <= r(3);
end architecture;
