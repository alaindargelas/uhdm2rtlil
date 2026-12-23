// A parameter with no default belongs in the parameter port list (LRM
// A.1.3): in the module body Surelog rejects it (CP0368).
module dut #(parameter logic [1:0] RESVAL)(output int o);
   assign o = int'(RESVAL);
endmodule

module top(output int o);
   dut #(
      .RESVAL(~(2'h0))
   ) u_dut(.o(o));
endmodule
