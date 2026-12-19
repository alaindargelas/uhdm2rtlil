# A design function wrapping the IEEE edge of a record field, used as a
# VALUE (o <= rising_edge(c)) rather than as a clocked process's edge test,
# must be refused (#2027).  Twin of vhdl_edge_user_fn_record_clock.
# top: vhdl_edge_user_fn_value_refused
# mode: uhdm-only
dut.vhd
