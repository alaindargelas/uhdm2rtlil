// A CHILD module's net declaration assignment is a continuous driver, never
// an initial value.  Surelog puts a child's `wire clobber = 1'b0;` on the
// ELABORATED instance only, whose cont_assign LHS is a ref_obj bound to the
// net; the net-type test saw the ref_obj, took it for a variable and stamped
// an \init beside the driver.  NVDLA's RAMDP_* models tie their clobber
// controls that way, and the miter stopped on "Conflicting init values"
// (#2591).  A top module was always fine: its LHS is the net itself.
module nda_bank (
  input  logic       c,
  input  logic [3:0] d,
  input  logic       clk,
  output logic [3:0] q
);
  always_ff @(posedge clk) if (!c) q <= d;
endmodule

module nda_ram (
  input  logic [3:0] d,
  input  logic       clk,
  output logic [3:0] q,
  output logic [1:0] k
);
  wire clobber = 1'b0;
  wire [1:0] kk = 2'b10;
  assign k = kk;
  nda_bank u (.c(clobber), .d(d), .clk(clk), .q(q));
endmodule

module child_net_decl_assign_no_init (
  input  logic [3:0] d,
  input  logic       clk,
  output logic [3:0] q,
  output logic [1:0] k
);
  nda_ram r (.d(d), .clk(clk), .q(q), .k(k));
endmodule
