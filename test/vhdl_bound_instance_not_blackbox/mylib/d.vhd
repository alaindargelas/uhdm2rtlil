-- An entity in library mylib (lib.map), not analyzed into work.
entity d is
  generic (K : natural := 0);
  port (a, b : in bit; y : out bit);
end entity;
architecture rtl of d is
begin
  y <= (a or b) when K = 2 else (a and b);
end architecture;
