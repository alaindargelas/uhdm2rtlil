// A SystemVerilog `byte` is SIGNED (LRM 6.11): -1 < 1.  Guards the VHDL
// character fix (#2266), which made a byte referenced from VHDL unsigned,
// against reaching SystemVerilog.
module sv_byte_signed_compare (input byte a, input byte b, output logic lt,
                               output byte mn, output logic [8:0] wide);
  assign lt = a < b;
  assign mn = (a < b) ? a : b;
  assign wide = a;        // sign-extended to 9 bits
endmodule
