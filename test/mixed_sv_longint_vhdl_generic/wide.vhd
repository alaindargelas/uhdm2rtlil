entity wide is
  generic (G : integer := 2**36);
  port (x : in integer range 0 to 2**40 - 1; s : out integer);
end entity;
architecture rtl of wide is
begin
  s <= x + G;
end architecture;
