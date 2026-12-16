library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity lsbidx is
  generic (W : integer := 8;
           B : integer := 3);
  port (r : in std_logic_vector(W-1 downto 0);
        idx : out unsigned(B-1 downto 0);
        vld : out std_logic);
end entity;
architecture rtl of lsbidx is
begin
  process (r) begin
    idx <= (others => '0');
    vld <= '0';
    for k in W-1 downto 0 loop
      if r(k) = '1' then
        idx <= to_unsigned(k, B);
        vld <= '1';
      end if;
    end loop;
  end process;
end architecture;
