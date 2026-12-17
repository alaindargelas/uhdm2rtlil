# A procedure whose IN actual is also written by an OUT of the same call or
# of the previous loop iteration (#2139, #2142): the IN read the variable's
# final value, a logic loop.
# top: vhdl_proc_inout_same_var
# mode: uhdm-only
dut.vhd
