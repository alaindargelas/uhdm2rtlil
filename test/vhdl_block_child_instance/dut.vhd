-- An instance inside a `block` of a CHILD entity (#2002).  `pair` has its
-- only instance in the block; `pair2` has one outside the block and one in
-- it.  Both used to lose the instance in the block: `pair` became a cell of
-- an empty blackbox, `pair2`'s y2 read 0.
entity pass1 is
  port (a : in bit; y : out bit);
end entity;
architecture one of pass1 is
begin
  y <= a;
end architecture;

entity inv is
  port (a : in bit; y : out bit);
end entity;
architecture one of inv is
begin
  y <= not a;
end architecture;

entity pair is
  port (x : in bit; y2 : out bit);
end entity;
architecture rtl of pair is
begin
  b : block
  begin
    u2 : entity work.pass1 port map (a => x, y => y2);
  end block;
end architecture;

entity pair2 is
  port (x : in bit; y1 : out bit; y2 : out bit);
end entity;
architecture rtl of pair2 is
begin
  u1 : entity work.inv port map (a => x, y => y1);
  b : block
  begin
    u2 : entity work.pass1 port map (a => x, y => y2);
  end block;
end architecture;

entity vhdl_block_child_instance is
  port (x : in bit; z : in bit; y2 : out bit; w1 : out bit; w2 : out bit);
end entity;
architecture rtl of vhdl_block_child_instance is
begin
  u : entity work.pair port map (x, y2);
  v : entity work.pair2 port map (x => z, y1 => w1, y2 => w2);
end architecture;
