-- An attribute read_uhdm cannot answer imported as an EMPTY value, and a
-- comparison with it was a silent constant: `rs'left = 20.0` read FALSE and
-- the design read on (GHDL VESTs tc3165..tc3173, tc314).  Surelog drops a
-- REAL subtype -- the prefix arrives as the base type `real`, with no range
-- (Surelog #5015) -- so the read is refused by name.  Passing twin:
-- vhdl_attr_range_string_formal.  Once Surelog keeps the subtype the
-- comparison folds exactly and this test becomes a passing one.
entity vhdl_attr_unsupported_refused is
  port (a : in  bit;
        y : out bit);
end entity;

architecture rtl of vhdl_attr_unsupported_refused is
  subtype rs is real range 20.0 downto 0.0;
begin
  y <= a when rs'left = 20.0 else not a;
end architecture;
