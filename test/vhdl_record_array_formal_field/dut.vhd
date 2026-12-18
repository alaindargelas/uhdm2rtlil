-- #2228: a field of an element of an unconstrained array-of-records formal
-- (`set(idx).lo`), with an ascending and a descending actual.
entity vhdl_record_array_formal_field is
  port (x    : in  natural range 0 to 511;
        y    : in  natural range 0 to 511;
        hit  : out boolean;
        ix   : out integer range -1 to 3;
        jx   : out integer range -1 to 3;
        span : out natural range 0 to 63);
end entity;

architecture a of vhdl_record_array_formal_field is
  type rec_t is record lo, hi : integer; end record;
  type recs_t is array (natural range <>) of rec_t;
  constant set2 : recs_t := ((lo => 100, hi => 200), (lo => 150, hi => 400));
  constant set3 : recs_t(3 downto 1) := ((lo => 10, hi => 60), (lo => 50, hi => 90), (lo => 300, hi => 305));

  function in_range (x : in integer; set : recs_t) return boolean is
  begin
    for idx in set'range loop
      if x >= set(idx).lo and x <= set(idx).hi then
        return true;
      end if;
    end loop;
    return false;
  end function;

  -- The first index (in the range's order) whose interval holds x.
  function first_hit (x : in integer; set : recs_t) return integer is
  begin
    for idx in set'range loop
      if x >= set(idx).lo and x <= set(idx).hi then
        return idx;
      end if;
    end loop;
    return -1;
  end function;

  -- A field read at an index that is not a loop variable.
  function width_at (k : natural; set : recs_t) return natural is
  begin
    return set(k).hi - set(k).lo;
  end function;
begin
  hit  <= in_range(x, set2);
  ix   <= first_hit(x, set2);
  jx   <= first_hit(y, set3);
  span <= width_at(y mod 3 + 1, set3) + x mod 2;
end architecture;
