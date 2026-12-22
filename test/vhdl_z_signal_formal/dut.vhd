-- A procedure called concurrently with a `signal inout` record formal
-- (GHDL gna/issue3271's st_pack): `ready <= source.ready` reads the
-- signal's value, and `source.ready <= 'Z'` drives the field with 'Z',
-- which contributes nothing to the resolved value (#2211).  A field the
-- procedure drives with 'Z' only when `en` is low is a tristate and stays.
library ieee;
use ieee.std_logic_1164.all;
package pkg is
  type st_t is record
    valid : std_logic;
    ready : std_logic;
  end record;
  procedure st_pack(signal source : inout st_t; signal valid : in std_logic;
                    signal ready : out std_logic);
  procedure tri(signal s : inout st_t; signal en, d : in std_logic);
end package;
package body pkg is
  procedure st_pack(signal source : inout st_t; signal valid : in std_logic;
                    signal ready : out std_logic) is
  begin
    source.valid <= valid;
    ready        <= source.ready;
    source.ready <= 'Z';
  end procedure;
  procedure tri(signal s : inout st_t; signal en, d : in std_logic) is
  begin
    s.valid <= d;
    s.ready <= 'Z';
    if en = '1' then
      s.ready <= d;
    end if;
  end procedure;
end package body;

library ieee;
use ieee.std_logic_1164.all;
use work.pkg.all;
entity ent is
  port (source : inout st_t; valid : in std_logic; ready : out std_logic);
end entity;
architecture behav of ent is
begin
  st_pack(source, valid, ready);
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use work.pkg.all;
entity tri_ent is
  port (s : inout st_t; en, d : in std_logic; r : out std_logic);
end entity;
architecture behav of tri_ent is
begin
  tri(s, en, d);
  r <= s.ready;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use work.pkg.all;
entity vhdl_z_signal_formal is
  port (valid, rdy_in, en, d : in std_logic := '0';
        ready, valid_o, r : out std_logic;
        check_1, check_2, check_3 : out boolean);
end entity;
architecture behav of vhdl_z_signal_formal is
  signal source, t : st_t;
  signal ready_s : std_logic;
begin
  inst : entity work.ent port map (source => source, valid => valid, ready => ready_s);
  source.ready <= rdy_in;
  ready   <= ready_s;
  valid_o <= source.valid;
  check_1 <= source.valid = valid;
  check_2 <= ready_s = rdy_in;
  u2 : entity work.tri_ent port map (s => t, en => en, d => d, r => r);
  check_3 <= en = '0' or r = d;
end architecture;
