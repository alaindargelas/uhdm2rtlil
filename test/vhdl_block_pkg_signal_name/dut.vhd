-- A block's signal 's' and the signal 's' of a package instantiated in
-- ANOTHER block are two signals (#2340): b2's s was connected to the
-- package's elements.  nvc --std=2019: ok1 and ok2 TRUE.
entity vhdl_block_pkg_signal_name is
  port ( k : in integer range -100 to 100; bv : in bit_vector(1 to 3);
         a : out bit_vector(1 to 3); ok1, ok2 : out boolean );
end entity;
architecture rtl of vhdl_block_pkg_signal_name is
  signal v : integer_vector(1 to 3);
begin
  b2: block is
    signal s : bit_vector(1 to 3);     -- same simple name as p.s below
  begin
    s <= bv;
    a <= s;
  end block;
  b3: block is
    package gp is
      generic ( type array_type is array (natural range <>) of integer );
      signal s : array_type(1 to 3);
    end package;
    package p is new gp generic map ( array_type => integer_vector );
  begin
    p.s <= (k, k + 1, k + 2);
    v <= p.s;
  end block;
  ok1 <= v(3) - v(2) = 1 and v(1) = k;
  ok2 <= a = bv;
end architecture;
