entity vsum is
  port (v   : in  integer_vector(0 to 2);
        sum : out integer;
        r   : out integer_vector(0 to 2));
end entity;
architecture rtl of vsum is
begin
  process (all) is
    variable s : integer;
  begin
    s := 0;
    for i in v'range loop
      s := s + v(i);
      r(2 - i) <= 2 * v(i);
    end loop;
    sum <= s;
  end process;
end architecture;
