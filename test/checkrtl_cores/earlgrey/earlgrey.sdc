# OpenTitan Earlgrey (top_earlgrey, Surelog's Earlgrey_f49474bc), mission mode.
# The AST clocks arrive as one packed struct port, ast_clks_t
# {clk_sys, clk_io, clk_usb, clk_aon}: bit 3 is clk_sys, bit 0 clk_aon.
create_clock -name clk_main -period 10.0   [get_ports ast_base_clks_i[3]]
create_clock -name clk_io   -period 10.4   [get_ports ast_base_clks_i[2]]
create_clock -name clk_usb  -period 20.8   [get_ports ast_base_clks_i[1]]
create_clock -name clk_aon  -period 5000.0 [get_ports ast_base_clks_i[0]]
# External interface clocks, through the pads.  The default pinmux target
# configuration takes JTAG TCK from MIO pad 0 (pinmux_pkg::DefaultTargetCfg
# tck_idx); the SPI device clock is DIO pad DioSpiDeviceSck = 12.
create_clock -name jtag_tck -period 100.0  [get_ports mio_in_i[0]]
create_clock -name spi_sck  -period 40.0   [get_ports dio_in_i[12]]
# The SPI device also clocks its chip-select logic with CSB itself (DIO pad
# DioSpiDeviceCsb = 13).
create_clock -name spi_csb  -period 40.0   [get_ports dio_in_i[13]]
# Clocks divided from clk_io inside clkmgr (prim_clock_div instances).
create_generated_clock -name clk_io_div2 -source [get_ports ast_base_clks_i[2]] -divide_by 2 [get_pins earlgrey_pd_aon/u_clkmgr/clk_io_div2]
create_generated_clock -name clk_io_div4 -source [get_ports ast_base_clks_i[2]] -divide_by 4 [get_pins earlgrey_pd_aon/u_clkmgr/clk_io_div4]
# The clock sources are asynchronous to each other; the divided clocks are
# synchronous to clk_io.
set_clock_groups -asynchronous \
    -group {clk_main} \
    -group {clk_io clk_io_div2 clk_io_div4} \
    -group {clk_usb} \
    -group {clk_aon} \
    -group {jtag_tck} \
    -group {spi_sck} \
    -group {spi_csb}
# The clock groups cut the paths between SPI and the system clock, and with
# them the bound the Gray pointers of the SPI device's asynchronous upload
# FIFOs rely on: bound the skew between their bits again.
set_bus_skew -from [get_clocks spi_sck] -to [get_clocks clk_io] 10.0
set_bus_skew -from [get_clocks clk_io] -to [get_clocks spi_sck] 10.0
# Mission mode: no scan.  scanmode_i is a prim_mubi4_t: 0 is not MuBi4True.
set_case_analysis 0 [get_ports scanmode_i]
set_case_analysis 0 [get_ports scan_en_i]
set_case_analysis 1 [get_ports scan_rst_ni]
