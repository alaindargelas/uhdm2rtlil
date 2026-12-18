# The initial values of the signals of a VHDL BLOCK statement (GhdlSynth
# issue2177 vlm5030_gl's power-on counter, #2027).  They were dropped --
# first because only the architecture's own nets were read for initial
# values, then because the sub-entity imported while the top was cleared
# the top's record of which signals the source assigns -- so the counter
# started at 0.  Reference: GHDL (its synthesis keeps initial values).
# top: vhdl_block_signal_init
# mode: uhdm-only
# ghdl: vhdl_block_signal_init dut.vhd -e vhdl_block_signal_init
# simref: ghdl_ref.v vhdl_block_signal_init
dut.vhd
