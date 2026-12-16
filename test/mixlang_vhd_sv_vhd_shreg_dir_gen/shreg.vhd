library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity shreg is
  generic (W : integer := 4;
           DEPTH : integer := 3);
  port (clk : in std_logic;
        rst : in std_logic;
        en : in std_logic;
        d : in std_logic_vector(W-1 downto 0);
        q : out std_logic_vector(W-1 downto 0));
end entity;
architecture rtl of shreg is
  type arr_t is array (0 to DEPTH-1) of std_logic_vector(W-1 downto 0);
  signal s : arr_t;
begin
  process (clk) begin
    if rising_edge(clk) then
      if rst = '1' then
        for k in 0 to DEPTH-1 loop s(k) <= (others => '0'); end loop;
      elsif en = '1' then
        s(0) <= d;
        for k in 1 to DEPTH-1 loop s(k) <= s(k-1); end loop;
      end if;
    end if;
  end process;
  q <= s(DEPTH-1);
end architecture;
