create_clock -name wclk -period 10 [get_ports wclk]
create_clock -name rclk -period 7 [get_ports rclk]
set_clock_groups -asynchronous -group {wclk} -group {rclk}
set f u_fifo
set_bus_skew -from [get_cells $f/rgray_reg*] -to [get_cells $f/rgray_w1_reg*] 5
set_bus_skew -from [get_cells ${f}/wgray_reg*] -to [get_cells ${f}/wgray_r1_reg*] 5
