// A sequential UDP's `initial q = 1'b0;` names the UDP's own `reg q`.  The
// UHDM elaborator bound `q` through the instantiating module, which has a
// wire `q`, and UhdmLint rejected the read with "Illegal lhs of type wire
// "q"" (ivtest pr298, br_ml20190806a).  The UDP is edge-sensitive: a
// level-sensitive (latch) table is refused by name by read_uhdm, which
// would make the read fail for a reason unrelated to the binding.
primitive udp_dff(q, c, d);
  output q;
  input  c;
  input  d;
  reg    q;
  initial q = 1'b0;
  table
  // c    d : q : q+
     (01) 1 : ? : 1 ;
     (01) 0 : ? : 0 ;
     (?0) ? : ? : - ;
     ?    * : ? : - ;
  endtable
endprimitive

module udp_shape_top(input e, input d, output q);
  udp_dff u(q, e, d);
endmodule
