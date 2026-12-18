# A procedure over simulation-only state (#2222) writes only an unread signal, so it is skipped and the read passes.
# -elabuhdm: under plain -synth, Surelog drops the procedure's statements
# (UH0720) before read_uhdm sees them (chipsalliance/Surelog#4696).
# top: vhdl_sim_state_proc_unread
# mode: uhdm-only
# surelog: -elabuhdm
dut.vhd
