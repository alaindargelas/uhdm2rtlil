# A clocked process whose edge is a call to a function of the design that
# wraps the IEEE edge of a record field: `rising_edge(c)` with
# `function rising_edge(signal clk : r_clk) return boolean is begin return
# rising_edge(clk.base) and clk.rise = '1'; end;` (GhdlSynth issue2177,
# #2027).  The single `return` is inlined with the formal replaced by the
# actual, so the edge is `c.base` and `c.rise` a load enable.  Before, the
# body's IEEE rising_edge was refused as an unrecognised clocked-process
# shape.  Reference: GHDL.
# top: vhdl_edge_user_fn_record_clock
# mode: uhdm-only
# ghdl: vhdl_edge_user_fn_record_clock dut.vhd -e vhdl_edge_user_fn_record_clock
# simref: ghdl_ref.v vhdl_edge_user_fn_record_clock
dut.vhd
