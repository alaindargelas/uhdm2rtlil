// #2245: a for loop in a function whose body writes the accumulator TWICE
// per iteration.  The unroller's "accumulative loop" shortcut re-evaluated
// only the body's first statement (`r = r * 2`), dropped the second write,
// and every function below returned 0 (or r's start value).
module func_loop_acc_two_writes(input  logic [3:0] d,
                                input  logic [3:0] e,
                                output logic [7:0] o_cond,
                                output logic [7:0] o_plain,
                                output logic [7:0] o_two);
  // Binary to integer, MSB first: shift, then a conditional add.
  function automatic [7:0] to_int(input logic [3:0] b);
    integer i;
    logic [7:0] r;
    r = 0;
    for (i = 3; i >= 0; i = i - 1) begin
      r = r * 2;
      if (b[i]) r = r + 1;
    end
    to_int = r;
  endfunction

  // Two unconditional writes: shift, then add the bit.
  function automatic [7:0] shift_add(input logic [3:0] b);
    integer i;
    logic [7:0] r;
    r = 0;
    for (i = 0; i < 4; i = i + 1) begin
      r = r << 1;
      r = r + b[3 - i];
    end
    shift_add = r;
  endfunction

  // The accumulator written by its first statement and again in a case.
  function automatic [7:0] weigh(input logic [3:0] b, input logic [3:0] w);
    integer i;
    logic [7:0] r;
    r = 8'd1;
    for (i = 0; i < 4; i = i + 1) begin
      r = r + w[i];
      case (b[i])
        1'b1: r = r ^ 8'h5A;
        default: r = r - 1;
      endcase
    end
    weigh = r;
  endfunction

  assign o_cond  = to_int(d);
  assign o_plain = shift_add(d ^ e);
  assign o_two   = weigh(d, e);
endmodule
