create_clock -period 40 [get_ports ca]
create_clock -period 32 [get_ports cb]
set_clock_groups -asynchronous -group ca -group cb
