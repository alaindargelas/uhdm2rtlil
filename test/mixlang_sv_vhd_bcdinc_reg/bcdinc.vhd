library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity bcdinc is
  generic (ND : integer := 2);
  port (d : in std_logic_vector(4*ND-1 downto 0);
        ci : in std_logic;
        q : out std_logic_vector(4*ND-1 downto 0);
        co : out std_logic);
end entity;
architecture rtl of bcdinc is
begin
  process (d, ci)
    variable c : std_logic;
    variable dg : unsigned(3 downto 0);
  begin
    c := ci;
    for k in 0 to ND-1 loop
      dg := unsigned(d(4*k+3 downto 4*k));
      if c = '1' then
        if dg >= 9 then
          dg := (others => '0');
        else
          dg := dg + 1;
          c := '0';
        end if;
      end if;
      q(4*k+3 downto 4*k) <= std_logic_vector(dg);
    end loop;
    co <= c;
  end process;
end architecture;
