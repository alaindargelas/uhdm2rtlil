# VHDL two instances (different generics) of SV instance of VHDL lfsr
# (Fibonacci LFSR with load, sync active-low reset, integer TAPS/SEED
# generics). Reference: ref.sv, an independent behavioural SV model
# (read_verilog, and the co-sim's RTL side).
# top: mixlang_vhd_sv_vhd_lfsr_pair_dir
# mode: uhdm-only
# simref: ref.sv mixlang_vhd_sv_vhd_lfsr_pair_dir_ref
lfsr.vhd
lfsr_dir1.sv
top.vhd
