-- Aggregate ACTUALS of a call Surelog no longer folds (UHDM #1318): an
-- `(others => x)` actual of a constrained array formal fills every
-- element (it read as zeros), and a positional RECORD aggregate takes the
-- record's member widths (`(a, t)` split the formal evenly, so the
-- value's low bits landed across `val` and `tag`).  Vhdl2019Cob
-- lrm_array_discrete_index / lrm_private_eq_generic.
entity vhdl_aggregate_actual_others_record is
  port (a  : in  integer range -1000 to 1000;
        t  : in  bit;
        o1 : out integer;
        o2 : out integer;
        o3 : out integer;
        o4 : out integer);
end entity;

architecture rtl of vhdl_aggregate_actual_others_record is
  type arr4 is array (0 to 3) of integer range -1000 to 1000;
  type rec is record
    val : integer range -2000 to 2000;
    tag : bit;
  end record;
  function wsum(v : arr4) return integer is
    variable s : integer := 0;
  begin
    for i in v'range loop
      s := s + (i + 1) * v(i);
    end loop;
    return s;
  end function;
  function sel(r : rec; x : integer) return integer is
  begin
    if r.tag = '1' then return r.val + x; end if;
    return r.val - x;
  end function;
begin
  o1 <= wsum((others => a)) + a;      -- 11 * a
  o2 <= wsum((others => 3)) + a;      -- 30 + a
  o3 <= sel((a, t), 3);               -- a + 3 or a - 3
  o4 <= sel((200, '0'), a);           -- 200 - a
end architecture;
