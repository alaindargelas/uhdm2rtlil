-- Signals and variables of a VHDL physical type (#2229): an object of the
-- type is an integer of its range in base units, and a physical literal is
-- its value in base units (`1 kHz` is 1000).  `f` measured 1 bit, so
-- `f <= n * 1 kHz` kept only bit 0 and `m` was constant 0.
entity vhdl_physical_type is
  port (n          : in  integer range 0 to 1000;
        m, md, mv  : out integer;
        check_1, check_2, check_3 : out boolean);
end entity;
architecture test of vhdl_physical_type is
  type freq is range 0 to 2000000000 units
    Hz;
    kHz = 1000 Hz;
    MHz = 1000 kHz;
  end units;
  -- A range below 0: a signed object.
  type dist is range -1000000 to 1000000 units
    um;
    mm = 1000 um;
  end units;
  signal f : freq;
  signal d : dist;
begin
  f <= n * 1 kHz;
  m <= f / 1 Hz;
  d <= -(n * 1 mm) / 10;
  md <= d / 1 um;
  check_1 <= m = n * 1000;
  check_2 <= (f > 500 kHz) = (n > 500) and (f >= 1 MHz) = (n >= 1000);
  check_3 <= (d < 0 um) = (n > 0);
  process (n)
    variable v : dist;
  begin
    v := n * 1 mm;
    mv <= v / 1 um;
  end process;
end architecture;
