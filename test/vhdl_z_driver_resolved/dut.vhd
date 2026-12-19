-- A 'Z' driven onto a resolved std_logic signal contributes nothing (#2211).
library ieee;
use ieee.std_logic_1164.all;
entity zent is
  port (s : inout std_logic; v : inout std_logic_vector(3 downto 0);
        o : out std_logic; ov : out std_logic_vector(3 downto 0));
end entity;
architecture a of zent is
begin
  o <= s;         -- the resolved value of s
  ov <= v;
  s <= 'Z';       -- no contribution
  v <= "ZZZZ";
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity zsrc is
  port (d : in std_logic; y : out std_logic);
end entity;
architecture a of zsrc is
begin
  y <= not d;
end architecture;

-- A PARTLY-'Z' constant drives its 0 and 1 bits: kept as it is.
library ieee;
use ieee.std_logic_1164.all;
entity zpart is
  port (pz : out std_logic_vector(3 downto 0));
end entity;
architecture a of zpart is
begin
  pz <= "ZZ01";
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity vhdl_z_driver_resolved is
  port (d : in std_logic; dv : in std_logic_vector(3 downto 0);
        q, r : out std_logic; qv : out std_logic_vector(3 downto 0);
        en : in std_logic; y : out std_logic;
        clk : in std_logic; pq, cq : out std_logic);
end entity;
architecture a of vhdl_z_driver_resolved is
  signal s, o, t, p, c : std_logic;
  signal v, ov : std_logic_vector(3 downto 0);
begin
  s <= d;
  v <= dv;
  u : entity work.zent port map (s => s, v => v, o => o, ov => ov);
  q <= o;
  qv <= ov;
  -- two concurrent drivers of a local signal, one of them 'Z'
  t <= 'Z';
  t <= not d;
  r <= t;
  -- a conditional 'Z' is a real tristate and stays one
  y <= d when en = '1' else 'Z';
  -- the real driver is a clocked process
  p <= 'Z';
  process (clk)
  begin
    if rising_edge(clk) then
      p <= d;
    end if;
  end process;
  pq <= p;
  -- the real driver is a child instance's out port
  c <= 'Z';
  k : entity work.zsrc port map (d => d, y => c);
  cq <= c;
end architecture;
