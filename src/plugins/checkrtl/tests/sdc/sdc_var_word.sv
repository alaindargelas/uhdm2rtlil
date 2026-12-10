// The async FIFO of ../cdc/cdc_fifo.sv one level down, for SDC files that
// name its registers through a variable inside a word (sdc_var_word.ys).
module sdc_var_word #(parameter int DW = 4) (
    input  logic wclk, rclk, wrst_n, rrst_n, winc, rinc,
    input  logic [DW-1:0] wdata,
    output logic [DW-1:0] q,
    output logic wfull, rempty);
  logic [DW-1:0] rdata;
  cdc_fifo u_fifo (.wclk(wclk), .rclk(rclk), .wrst_n(wrst_n), .rrst_n(rrst_n), .winc(winc), .rinc(rinc),
                   .wdata(wdata), .rdata(rdata), .wfull(wfull), .rempty(rempty));
  always_ff @(posedge rclk) q <= rdata;
endmodule
