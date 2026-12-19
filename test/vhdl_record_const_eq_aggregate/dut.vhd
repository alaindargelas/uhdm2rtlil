-- A RECORD constant compared with a positional aggregate of literals
-- (#2298): `c2 = (7, 8)` is true.  The comparison laid the aggregate out
-- as an ARRAY constant is (left element at the LSB, #2275), while a record
-- keeps its first field at the MSB, so the fields were compared crossed
-- and `c2 = (7, 8)` was false (`c2 = (8, 7)` true).  An array constant
-- compared the same way (ca) keeps the #2275 layout.  Each result selects
-- between en and not en, so every output depends on an input.
entity vhdl_record_const_eq_aggregate is
  port (en : in boolean;
        o_rec, o_rec_x, o_ne, o_arr : out boolean);
end entity;

architecture rtl of vhdl_record_const_eq_aggregate is
  type rec is record
    x, y : integer;
  end record;
  constant c2 : rec := (7, 8);
  constant c3 : rec := (5, 9);
  constant ca : integer_vector(1 downto 0) := (3, 4);
begin
  o_rec   <= en when c2 = (7, 8) else not en;
  o_rec_x <= en when c2 = (8, 7) else not en;
  o_ne    <= en when c3 /= (5, 9) else not en;
  o_arr   <= en when ca = (3, 4) else not en;
end architecture;
