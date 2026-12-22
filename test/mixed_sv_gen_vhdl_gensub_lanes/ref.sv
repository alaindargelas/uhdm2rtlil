// Reference model of top.sv + lanes.vhd for the Verilator co-sim.
module mixed_sv_gen_vhdl_gensub_lanes_ref (
  input  logic [7:0]  x,
  output logic [79:0] y
);
  for (genvar k = 0; k < 2; k++) begin : g
    for (genvar i = 0; i < 4; i++) begin : l
      assign y[40 * k + 10 * i +: 10] = 10'({2'b00, x} * (2 * i + 3) + 100 * k + i);
    end
  end
endmodule
