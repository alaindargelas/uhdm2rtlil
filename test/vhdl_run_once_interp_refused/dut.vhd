-- A run-once `process (all)` (it reads no signal) goes through the reader's
-- integer interpreter, which has no array values: the aggregate initial
-- value and `v(1 to 3) & x"FF"` read as 0 with only a warning, so check
-- read FALSE (#2383, GHDL issue1657).  The read is refused instead.
-- Passing twin: vhdl_run_once_interp_ops.
entity vhdl_run_once_interp_refused is
  port (a : in bit; y : out bit);
end entity;
architecture rtl of vhdl_run_once_interp_refused is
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
