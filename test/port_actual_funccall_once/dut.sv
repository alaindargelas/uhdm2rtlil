// A function call inside an operation on an INPUT-port actual (#2262).  The
// port gives the operation a context width (yosys#6629), and measuring the
// call's width for it imported -- inlined -- the call a first time; the
// operand was then imported again, and the first copy stayed in the netlist,
// read by nothing (earlgrey spi_device's mubi4_test_true_strict sel_i).
package port_actual_funccall_once_pk;
  function automatic logic is6(logic [3:0] v); return v == 4'h6; endfunction
  function automatic logic [3:0] inc(logic [3:0] v); return v + 4'd1; endfunction
endpackage

module port_actual_funccall_once_sub (input logic s, input logic [3:0] x, input logic a,
                                      output logic o, output logic [3:0] y);
  assign o = s & a;
  assign y = x;
endmodule

module port_actual_funccall_once (input logic a, input logic [3:0] sm, input logic m,
                                  input logic [3:0] k, output logic o1, output logic [3:0] y1);
  port_actual_funccall_once_sub u1 (.s(port_actual_funccall_once_pk::is6(sm) | m),
                                    .x(port_actual_funccall_once_pk::inc(k) ^ sm),
                                    .a(a), .o(o1), .y(y1));
endmodule
