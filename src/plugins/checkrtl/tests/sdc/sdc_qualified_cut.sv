// A bus held by a toggle handshake (#1989): it crosses with no
// synchronizer, and the register that takes it loads on the toggle,
// synchronized from the clock of the bus -- the multi-cycle path
// formulation rule cdc accepts (reconv.cc).
module sdc_qualified_cut (
    input  logic       clk_a,
    input  logic       clk_b,
    input  logic       rst_n,
    input  logic       send,
    input  logic [7:0] d,
    output logic [7:0] y
);
    logic [7:0] a_data;
    logic       a_toggle;
    always_ff @(posedge clk_a or negedge rst_n)
        if (!rst_n) begin
            a_data   <= '0;
            a_toggle <= 1'b0;
        end else if (send) begin
            a_data   <= d;
            a_toggle <= ~a_toggle;
        end
    logic b_q1, b_q2, b_q3;
    always_ff @(posedge clk_b or negedge rst_n)
        if (!rst_n) {b_q3, b_q2, b_q1} <= '0;
        else        {b_q3, b_q2, b_q1} <= {b_q2, b_q1, a_toggle};
    always_ff @(posedge clk_b or negedge rst_n)
        if (!rst_n)            y <= '0;
        else if (b_q3 ^ b_q2)  y <= a_data;
endmodule
