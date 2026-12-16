# SV two instances (different generics) of VHDL lfsr (Fibonacci LFSR with
# load, sync active-low reset, integer TAPS/SEED generics). Reference:
# ref.sv, an independent behavioural SV model (read_verilog, and the
# co-sim's RTL side).
# top: mixlang_sv_vhd_lfsr_pair
# mode: uhdm-only
# simref: ref.sv mixlang_sv_vhd_lfsr_pair_ref
lfsr.vhd
top.sv
