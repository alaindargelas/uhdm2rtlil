-- A run-once `process (all)` (it reads no signal) over an array of
-- bit_vector the reader's integer interpreter has no value for: the
-- aggregate initial value and `v(1 to 3) & x"FF"` read as 0, so ok read
-- FALSE (#2383, GHDL issue1657).  The process is now lowered as
-- combinational logic instead, and ok is TRUE: y = a.
entity vhdl_run_once_bva_concat is
  port (a : in bit; y : out bit);
end entity;
architecture rtl of vhdl_run_once_bva_concat is
  signal ok : boolean;
begin
  process (all)
    type bva is array (natural range <>) of bit_vector;
    variable v : bva(0 to 3)(7 downto 0) := (others => (others => '0'));
  begin
    v := v(1 to 3) & bit_vector'(x"FF");
    ok <= v(3) = x"FF";
  end process;
  y <= a when ok else not a;
end architecture;
