// Reduction operators in a function folded at compile time.  The evaluator
// did not model them, so (since it gives up on what it cannot compute) a
// call on a constant came out all X: OpenTitan's prim_secded_inv_39_32_enc('0)
// gave rv_core_ibex's instr_wdata_intg the constant 7'bx instead of 7'h2a.
package feval_reduction_pkg;
  // prim_secded_pkg::prim_secded_inv_39_32_enc, verbatim.
  function automatic logic [38:0] secded_inv_39_32_enc(logic [31:0] data_i);
    logic [38:0] data_o;
    data_o = 39'(data_i);
    data_o[32] = ^(data_o & 39'h002606BD25);
    data_o[33] = ^(data_o & 39'h00DEBA8050);
    data_o[34] = ^(data_o & 39'h00413D89AA);
    data_o[35] = ^(data_o & 39'h0031234ED1);
    data_o[36] = ^(data_o & 39'h00C2C1323B);
    data_o[37] = ^(data_o & 39'h002DCC624C);
    data_o[38] = ^(data_o & 39'h0098505586);
    data_o ^= 39'h2A00000000;
    return data_o;
  endfunction

  // The reduction operators, one result bit each, through a local.  (~&
  // needs UHDM #1332: before it, ExprEval folded a constant ~& over 32 bits,
  // so ~&8'hff read 1 before the reader saw it.)
  function automatic logic [5:0] reduce_all(logic [7:0] v);
    logic [5:0] r;
    r = 6'(v);
    r[5] = ~&v;
    r[4] = &v;
    r[3] = |v;
    r[2] = ~|v;
    r[1] = ^v;
    r[0] = ~^v;
    return r;
  endfunction
endpackage

module dut (
  input  logic [31:0] x,
  output logic [6:0]  intg_zero,   // 7'h2a
  output logic [31:0] data_zero,   // 0
  output logic [6:0]  intg_const,  // 7'h47
  output logic [6:0]  intg_var,    // the run-time encoder
  output logic [5:0]  r_00,        // 6'b100101
  output logic [5:0]  r_ff,        // 6'b011001
  output logic [5:0]  r_01,        // 6'b101010
  output logic [5:0]  r_03         // 6'b101001
);
  import feval_reduction_pkg::*;
  logic [31:0] unused_const, unused_var;
  assign {intg_zero, data_zero} = secded_inv_39_32_enc('0);
  assign {intg_const, unused_const} = secded_inv_39_32_enc(32'h12345678);
  assign {intg_var, unused_var} = secded_inv_39_32_enc(x);
  assign r_00 = reduce_all(8'h00);
  assign r_ff = reduce_all(8'hff);
  assign r_01 = reduce_all(8'h01);
  assign r_03 = reduce_all(8'h03);
endmodule
