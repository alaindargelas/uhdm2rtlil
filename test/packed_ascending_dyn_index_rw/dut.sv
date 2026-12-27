// A dynamic index into an ASCENDING packed array (#2478): element 0 is the
// leftmost, the most significant one.  Read and write, on a net, a
// variable, a port and a struct field.
module packed_ascending_dyn_index_rw (input logic [1:0] addr,
    input logic [0:3][7:0] pin, input logic [7:0] x,
    output logic [7:0] rn, output logic [7:0] rv, output logic [7:0] rp,
    output logic [7:0] rs,
    output logic [0:3][7:0] wv, output logic [0:3][7:0] wp,
    output logic [31:0] ws);
  typedef struct packed { logic [3:0] tag; logic [0:3][7:0] d; } st;
  wire logic [0:3][7:0] n = {8'h10, 8'h11, 8'h12, 8'h13};
  logic [0:3][7:0] v;
  st s;
  assign v = {8'h20, 8'h21, 8'h22, 8'h23};
  assign s = '{tag: 4'h5, d: {8'h30, 8'h31, 8'h32, 8'h33}};
  assign rn = n[addr];
  assign rv = v[addr];
  assign rp = pin[addr];
  assign rs = s.d[addr];
  always_comb begin
    wv = {8'h40, 8'h41, 8'h42, 8'h43};
    wv[addr] = x;
  end
  always_comb begin
    wp = pin;
    wp[addr] = x;
  end
  st t;
  always_comb begin
    t = s;
    t.d[addr] = x;
    ws = t.d;
  end
endmodule
