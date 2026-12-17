-- The predefined MAXIMUM / MINIMUM (#2209): of two narrow NATURALs (7-bit
-- unsigned ports, compared as signed: maximum(100, 0) gave 0), and the
-- reduction form of an integer_vector (unbound, it had no value).
entity vhdl_maximum_minimum is
  port (a, b       : in  natural range 0 to 100;
        n1, n2, n3 : in  integer range -50 to 50;
        mx, mn     : out natural range 0 to 100;    -- maximum(a, b), minimum(a, b)
        vmx, vmn   : out integer range -50 to 50);   -- maximum(v), minimum(v)
end entity;
architecture test of vhdl_maximum_minimum is
  signal v : integer_vector(1 to 3) := (0, 0, 0);
begin
  v <= (n1, n2, n3);
  mx <= maximum(a, b);
  mn <= minimum(a, b);
  vmx <= maximum(v);
  vmn <= minimum(v);
end architecture;
