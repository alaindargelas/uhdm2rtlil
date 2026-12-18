# A procedure over simulation-only state (#2222) must be refused: its signal formal drives the port z.
# -elabuhdm: under plain -synth, Surelog drops the procedure's statements
# (UH0720) before read_uhdm sees them (chipsalliance/Surelog#4696).
# top: vhdl_sim_state_proc_shared_read
# mode: uhdm-only
# surelog: -elabuhdm
dut.vhd
