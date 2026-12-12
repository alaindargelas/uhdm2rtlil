// '{default: <struct>} over an unpacked array of structs: every ELEMENT is
// the struct (UHDM#1263 stopped rewriting it to one operand per member).
module param_unpacked_struct_array_default (
  input  logic [1:0] i,
  output logic [7:0] a_o,
  output logic [3:0] b_o
);
  typedef struct packed { logic [7:0] a; logic [3:0] b; } s_t;
  localparam s_t DEF = '{a: 8'hA5, b: 4'h3};
  localparam s_t TBL [3] = '{default: DEF};
  localparam s_t TBL2 [3] = '{1: '{a: 8'h11, b: 4'h2}, default: DEF};
  always_comb begin
    a_o = (i == 2'd3) ? TBL2[1].a : TBL[i].a;
    b_o = (i == 2'd3) ? TBL2[2].b : TBL[i].b;
  end
endmodule
