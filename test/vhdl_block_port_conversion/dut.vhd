entity vhdl_block_port_conversion is
  port (si : in integer_vector(1 to 4); so : out integer_vector(1 to 4);
        check_1, check_2 : out boolean);
end;
architecture rtl of vhdl_block_port_conversion is
  subtype iv4 is integer_vector(1 to 4);
  function inc (x : integer_vector) return iv4 is
    variable r : integer_vector(1 to 4);
    alias xx : integer_vector(1 to 4) is x;
  begin
    for i in 1 to 4 loop r(i) := xx(i) + 1; end loop;
    return r;
  end function;
begin
  b: block is
    port (pi : in integer_vector; po : out integer_vector);
    port map (pi => inc(si), inc(po) => so);
  begin
    po(1) <= pi(1) * 3;
    po(2 to po'length) <= pi(2 to pi'length);
  end block;
  check_1 <= so(1) = (si(1) + 1) * 3 + 1;
  check_2 <= so(4) = si(4) + 2;
end;
