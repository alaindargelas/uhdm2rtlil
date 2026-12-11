# A VHDL clocked process written as `wait until clk = '1'; S` (#2020).
# GHDL's synthesis infers a latch for this form, so there is no GHDL
# reference; test_structural.ys checks the flop.
# top: vhdl_wait_until_level
# mode: uhdm-only
dut.vhd
