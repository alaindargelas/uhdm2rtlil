-- get_u returns (x => (5, 6)) with x an UNCONSTRAINED integer_vector: the
-- fold packed the integers at 32 bits into a 64-bit result (#2343,
-- Vhdl2019Cob nvc signal32).
entity dut is
  port ( o0, o1 : out integer; ok1, ok2, ok3 : out boolean );
end entity;
architecture rtl of dut is
  type rec_u is record
    x : integer_vector;
  end record;
  function get_u return rec_u is
  begin
    return (x => (5, 6));
  end function;
  subtype rec_u2 is rec_u(x(0 to 1));
  function get_u2 return rec_u2 is
  begin
    return (x => (5, 6));
  end function;
  signal s1, s2, s3 : rec_u(x(0 to 1));
begin
  s1 <= (x => (5, 6));
  s2 <= get_u2;
  s3 <= get_u;
  o0 <= s3.x(0);
  o1 <= s3.x(1);
  ok1 <= s1.x = (5, 6);
  ok2 <= s2.x = (5, 6);
  ok3 <= s3.x = (5, 6);
end architecture;
