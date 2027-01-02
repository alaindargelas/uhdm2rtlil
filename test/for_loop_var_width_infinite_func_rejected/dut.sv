// A loop the width of its variable makes endless, in a function body: k is
// 3 bits, so `k < 8` holds for every value it can take, k + 1 wraps 7 to 0
// and the loop never ends.  Verilator 5.054 refuses it (%Warning-INFINITELOOP
// "condition always true").  The reader must refuse it too, naming the
// function, not unroll it eight times.
module for_loop_var_width_infinite_func_rejected(input [7:0] a, output [3:0] y);
  function automatic [3:0] ones(input [7:0] v);
    reg [2:0] k;
    begin
      ones = 0;
      for (k = 0; k < 8; k++)
        ones = ones + v[k];
    end
  endfunction
  assign y = ones(a);
endmodule
