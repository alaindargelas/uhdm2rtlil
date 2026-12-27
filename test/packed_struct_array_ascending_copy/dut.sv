// An ASCENDING packed array of packed structs (#2476): `typedef el [0:4]
// arr` has element 0 at the MSB end.  A typedef'd array has no range of its
// own, so `m[1]` and `w[1] = x` took one BIT; a field write `v[0].val`
// landed at the LSB end; and an `arr v` declared in the always_comb, its
// type unknown to the field-write path, wrote through `v = memin` into the
// module's inputs.
// read_verilog segfaults on an element write to a block-local `arr v`;
// the $unit-scope function makes it stop with an error first, and
// read_slang is the reference (test_slang_equiv.ys).
typedef struct packed { logic [7:0] val; logic odd; } el;
typedef el [0:4] arr;
function automatic logic [8:0] pass9(logic [8:0] x);
  return x;
endfunction
module packed_struct_array_ascending_copy (input logic [7:0] val,
    input logic [44:0] memin, input logic [2:0] a, input logic [8:0] x,
    output logic [44:0] o, output logic [8:0] r1, output logic [8:0] r2,
    output logic [44:0] ow);
  arr mem, w;
  assign mem = memin;
  assign r1 = pass9(mem[1]);
  assign r2 = (a <= 3'd4) ? mem[a] : 9'd0;
  always_comb begin
    arr v;
    for (int i = 1; (i <= 4); i = (i + 1))
      begin
        v[i] = mem[(i - 1)];
      end
    v[0].val = val;
    v[0].odd = 1'b1;
    o = v;
  end
  always_comb begin
    w = '0;
    w[1] = x;
    w[3].odd = x[0];
    ow = w;
  end
endmodule
