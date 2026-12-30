// Package constants and initialized variables, read through an import by
// several modules and instances and never written (Surelog #4996: they are
// the package's objects, not a copy in each importer).  Each reader gets the
// initializer's value.
package pci_pkg;
  const logic [4:0] CTL_NOP = 5'b10011;
  localparam logic [7:0] LP = 8'h3c;
  logic [7:0] k = 8'h5a;
  int unsigned seed = 5;
endpackage

// Each reader reads every bit of each name, so a copy of the name (a
// Surelog without #4996) is read in full too.
module pci_rd_a (input logic [7:0] d, output logic [7:0] q, output logic [3:0] op);
  import pci_pkg::*;
  assign q = d ^ k ^ seed[7:0] ^ seed[15:8] ^ seed[23:16] ^ seed[31:24];
  assign op = CTL_NOP[4:1] ^ {3'b000, CTL_NOP[0]};
endmodule

module pci_rd_b (input logic [7:0] d, output logic [7:0] q, output logic en,
                 output logic [7:0] s);
  import pci_pkg::*;
  assign q = d + k + LP;
  assign en = CTL_NOP[0] ^ (^CTL_NOP[4:1]);
  assign s = seed[7:0] + seed[15:8] + seed[23:16] + seed[31:24];
endmodule

module pkg_const_import_readers (
  input  logic [7:0] d,
  output logic [7:0] qa0, qa1, qb, s,
  output logic [3:0] op0, op1,
  output logic       en
);
  pci_rd_a a0 (.d(d), .q(qa0), .op(op0));
  pci_rd_a a1 (.d(~d), .q(qa1), .op(op1));
  pci_rd_b b (.d(d), .q(qb), .en(en), .s(s));
endmodule
