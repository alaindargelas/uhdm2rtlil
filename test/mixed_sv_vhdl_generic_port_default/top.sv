// A VHDL entity WITH GENERICS under an SV parent: an in port left
// unconnected (omitted, or .b()) takes its default (#2345).
module mixed_sv_vhdl_generic_port_default (input logic [7:0] a, output logic check_1, check_2, check_3);
  logic [7:0] y1, y2, y3;
  sub u1 (.a(a), .y(y1));
  sub #(.G(1)) u2 (.a(a), .b(), .y(y2));
  sub #(.G(2)) u3 (.a(a), .b(8'h33), .y(y3));
  assign check_1 = (y1 == (a ^ 8'h10));
  assign check_2 = (y2 == (a ^ 8'h10));
  assign check_3 = (y3 == (a ^ 8'h33));
endmodule
