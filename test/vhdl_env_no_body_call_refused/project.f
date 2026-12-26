# A call of std.env gmtime, which has no body: its value belongs to
# the simulator at run time, and main read it as an empty value (#2323).
# top: vhdl_env_no_body_call_refused
# mode: uhdm-only
dut.vhd
