# VHDL concurrent procedure calls (LRM 11.4), labeled and unlabeled, one
# with a constant actual: Surelog (#4504) lowers each to
# `always @(<signals>) <call>`; before it the labeled form was dropped.
# top: vhdl_concurrent_proc_call
# mode: uhdm-only
# ghdl: vhdl_concurrent_proc_call dut.vhd -e vhdl_concurrent_proc_call
# simref: ghdl_ref.v vhdl_concurrent_proc_call
dut.vhd
