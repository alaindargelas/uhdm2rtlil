# s has two drivers (two processes), so read_uhdm refuses it: the resolved-drivers refusal (#2211) fires before the metavalue one, which would also apply.
# top: vhdl_std_ulogic_meta_resolved_refused
# mode: uhdm-only
dut.vhd
