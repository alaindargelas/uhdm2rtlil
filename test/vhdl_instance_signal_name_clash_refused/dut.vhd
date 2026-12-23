-- An instance labelled like a signal of the same architecture (nvc
-- issue1610): VHDL declares a name once in a region, so this is illegal.
-- Surelog accepts it; the reader then tripped a yosys assertion
-- (count_id(id) == 0) when adding the cell, as RTLIL keeps wires and cells
-- in one namespace.  The read must fail with a clean error instead.
entity sub is
  port (i : in bit; o : out bit);
end entity;
architecture rtl of sub is
begin
  o <= i;
end architecture;

entity vhdl_instance_signal_name_clash_refused is
  port (a : in bit; y : out bit);
end entity;
architecture rtl of vhdl_instance_signal_name_clash_refused is
  signal u : bit;
begin
  u <= a;
  u : entity work.sub port map (i => u, o => y);
end architecture;
