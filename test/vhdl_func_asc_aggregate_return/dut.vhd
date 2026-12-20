-- A function evaluated at elaboration that returns a positional aggregate
-- of an ascending array type keeps its element order (#2286, #2171):
-- C(0) = 1 and C(2) = 3, as nvc gives (it came out reversed, C(0) = 3).
entity vhdl_func_asc_aggregate_return is
  port (ok : out boolean);
end entity;
architecture a of vhdl_func_asc_aggregate_return is
  type iv3 is array (0 to 2) of integer;
  function fa return iv3 is
  begin
    return (1, 2, 3);
  end function;
  constant C : iv3 := fa;
begin
  ok <= C(0) = 1 and C(2) = 3;
end architecture;
