// A port of a TYPEDEF'd unpacked array whose element is itself a typedef
// (#2202): `typedef byte_t word_arr [0:3]; input word_arr w`.  The
// dimensions live on the typedef's array_typespec, not on the port object,
// and the port measured ONE element (8 bits): w[1..3] were undriven and
// the sum read only w[0].
package typedef_unpacked_port_typedef_elem_pkg;
  typedef logic [7:0] byte_t;
  typedef byte_t word_arr [0:3];
endpackage

module typedef_unpacked_port_typedef_elem_sum
  import typedef_unpacked_port_typedef_elem_pkg::*;
  (input word_arr w, output logic [9:0] sum);
  assign sum = 10'(w[0]) + 10'(w[1]) + 10'(w[2]) + 10'(w[3]);
endmodule

module typedef_unpacked_port_typedef_elem
  import typedef_unpacked_port_typedef_elem_pkg::*;
  (input logic [7:0] b0, b1, b2, b3, output logic [9:0] sum);
  word_arr w;
  assign w[0] = b0; assign w[1] = b1; assign w[2] = b2; assign w[3] = b3;
  typedef_unpacked_port_typedef_elem_sum u (.w(w), .sum(sum));
endmodule
