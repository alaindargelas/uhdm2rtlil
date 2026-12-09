// Issue #1960: checkrtl segfaulted on this asynchronous FIFO model (a register
// whose next value is a constant has no data input to walk).
module cdc_fifo_const_d (
    input  logic        clk_a,
    input  logic        clk_b,
    input  logic        rst_n,
    input  logic [79:0] d,
    input  logic        push,
    input  logic        pop,
    output logic [79:0] y
);
  logic [79:0] d_q, f_do;
  logic        push_q, pop_q, f_rst_n;
  always_ff @(posedge clk_a or negedge rst_n) begin
    if (!rst_n) begin
      f_rst_n <= 1'b0;
      pop_q   <= 1'b0;
    end
    else begin
      f_rst_n <= 1'b1;
      pop_q   <= pop;
    end
  end
  always_ff @(posedge clk_b or negedge rst_n) begin
    if (!rst_n) push_q <= 1'b0;
    else push_q <= push;
  end
  always_ff @(posedge clk_b) d_q <= d;
  always_ff @(posedge clk_a) y <= f_do ^ {80{pop_q}};
  CC_FIFO_40K #(
      .RAM_MODE  ("SDP"),
      .FIFO_MODE ("ASYNC"),
      .A_WIDTH   (80),
      .B_WIDTH   (80)
  ) u_fifo (
      .A_DO    (f_do[39:0]),
      .B_DO    (f_do[79:40]),
      .A_CLK   (clk_a),
      .A_EN    (pop_q),
      .A_DI    (d_q[39:0]),
      .B_DI    (d_q[79:40]),
      .A_BM    ('1),
      .B_BM    ('1),
      .B_CLK   (clk_b),
      .B_EN    (push_q),
      .B_WE    (1'b1),
      .F_RST_N (f_rst_n)
  );
endmodule

module CC_FIFO_40K #(
    parameter LOC = "UNPLACED",
    parameter DYN_STAT_SELECT = 1'b0,
    parameter [14:0] ALMOST_FULL_OFFSET = 15'b0,
    parameter [14:0] ALMOST_EMPTY_OFFSET = 15'b0,
    parameter A_WIDTH = 0,
    parameter B_WIDTH = 0,
    parameter RAM_MODE = "TDP",
    parameter FIFO_MODE = "SYNC",
    parameter A_CLK_INV = 1'b0,
    parameter B_CLK_INV = 1'b0,
    parameter A_EN_INV = 1'b0,
    parameter B_EN_INV = 1'b0,
    parameter A_WE_INV = 1'b0,
    parameter B_WE_INV = 1'b0,
    parameter A_DO_REG = 1'b0,
    parameter B_DO_REG = 1'b0,
    parameter A_ECC_EN = 1'b0,
    parameter B_ECC_EN = 1'b0
) (
    output logic        A_ECC_1B_ERR,
    output logic        B_ECC_1B_ERR,
    output logic        A_ECC_2B_ERR,
    output logic        B_ECC_2B_ERR,
    output logic [39:0] A_DO,
    output logic [39:0] B_DO,
    input  logic        A_CLK,
    input  logic        A_EN,
    input  logic [39:0] A_DI,
    input  logic [39:0] B_DI,
    input  logic [39:0] A_BM,
    input  logic [39:0] B_BM,
    input  logic        B_CLK,
    input  logic        B_EN,
    input  logic        B_WE,
    input  logic        F_RST_N,
    input  logic [14:0] F_ALMOST_FULL_OFFSET,
    input  logic [14:0] F_ALMOST_EMPTY_OFFSET,
    output logic        F_FULL,
    output logic        F_EMPTY,
    output logic        F_ALMOST_FULL,
    output logic        F_ALMOST_EMPTY,
    output logic        F_RD_ERROR,
    output logic        F_WR_ERROR,
    output logic [15:0] F_RD_PTR,
    output logic [15:0] F_WR_PTR
);

  localparam ASYNC = (FIFO_MODE == "ASYNC");

  logic        rd_clk, wr_clk;
  logic [ 1:0] rd_rst_q, wr_rst_q;
  logic [79:0] mem[0:511];
  logic [ 9:0] rd_ptr, wr_ptr;
  logic [ 9:0] rd_gray, wr_gray;
  logic [ 9:0] rd_gray_s1, rd_gray_s2, wr_gray_s1, wr_gray_s2;
  logic [ 9:0] rd_seen, wr_seen;
  logic [79:0] rd_word = 80'h0;
  logic [79:0] wr_word;
  logic        ram_we, ram_re;
  logic [ 9:0] fill_w, fill_r;
  logic [14:0] af_offset, ae_offset;

  assign rd_clk = A_CLK;
  assign wr_clk = ASYNC ? B_CLK : A_CLK;

  always_ff @(posedge rd_clk or negedge F_RST_N) begin
    if (!F_RST_N) rd_rst_q <= 2'b00;
    else rd_rst_q <= {rd_rst_q[0], 1'b1};
  end
  always_ff @(posedge wr_clk or negedge F_RST_N) begin
    if (!F_RST_N) wr_rst_q <= 2'b00;
    else wr_rst_q <= {wr_rst_q[0], 1'b1};
  end

  function automatic [9:0] gray2bin(input [9:0] g);
    integer i;
    begin
      gray2bin[9] = g[9];
      for (i = 8; i >= 0; i = i - 1) gray2bin[i] = gray2bin[i+1] ^ g[i];
    end
  endfunction

  always_ff @(posedge rd_clk or negedge rd_rst_q[1]) begin
    if (!rd_rst_q[1]) begin
      wr_gray_s1 <= 10'd0;
      wr_gray_s2 <= 10'd0;
    end
    else begin
      wr_gray_s1 <= wr_gray;
      wr_gray_s2 <= wr_gray_s1;
    end
  end
  always_ff @(posedge wr_clk or negedge wr_rst_q[1]) begin
    if (!wr_rst_q[1]) begin
      rd_gray_s1 <= 10'd0;
      rd_gray_s2 <= 10'd0;
    end
    else begin
      rd_gray_s1 <= rd_gray;
      rd_gray_s2 <= rd_gray_s1;
    end
  end
  assign wr_seen = ASYNC ? gray2bin(wr_gray_s2) : wr_ptr;
  assign rd_seen = ASYNC ? gray2bin(rd_gray_s2) : rd_ptr;

  assign af_offset      = DYN_STAT_SELECT ? F_ALMOST_FULL_OFFSET : ALMOST_FULL_OFFSET;
  assign ae_offset      = DYN_STAT_SELECT ? F_ALMOST_EMPTY_OFFSET : ALMOST_EMPTY_OFFSET;
  assign fill_w         = wr_ptr - rd_seen;
  assign fill_r         = wr_seen - rd_ptr;
  assign F_FULL         = (fill_w == 10'd512);
  assign F_ALMOST_FULL  = ({5'd0, fill_w} >= (15'd512 - af_offset));
  assign F_EMPTY        = (fill_r == 10'd0);
  assign F_ALMOST_EMPTY = ({5'd0, fill_r} <= ae_offset);
  assign F_WR_ERROR     = F_FULL & B_EN & B_WE;
  assign F_RD_ERROR     = F_EMPTY & A_EN;
  assign F_WR_PTR       = {6'd0, wr_ptr};
  assign F_RD_PTR       = {6'd0, rd_ptr};

  assign ram_we  = ~F_FULL & B_EN & B_WE;
  assign wr_word = {B_DI, A_DI};

  always_ff @(posedge wr_clk or negedge wr_rst_q[1]) begin
    if (!wr_rst_q[1]) begin
      wr_ptr  <= 10'd0;
      wr_gray <= 10'd0;
    end
    else if (ram_we) begin
      wr_ptr  <= wr_ptr + 10'd1;
      wr_gray <= (wr_ptr + 10'd1) ^ ((wr_ptr + 10'd1) >> 1);
    end
  end

  always_ff @(posedge wr_clk) begin
    if (ram_we) begin
      mem[wr_ptr[8:0]] <= (mem[wr_ptr[8:0]] & ~{B_BM, A_BM}) | (wr_word & {B_BM, A_BM});
    end
  end

  assign ram_re = ~F_EMPTY & A_EN;

  always_ff @(posedge rd_clk or negedge rd_rst_q[1]) begin
    if (!rd_rst_q[1]) begin
      rd_ptr  <= 10'd0;
      rd_gray <= 10'd0;
    end
    else if (ram_re) begin
      rd_ptr  <= rd_ptr + 10'd1;
      rd_gray <= (rd_ptr + 10'd1) ^ ((rd_ptr + 10'd1) >> 1);
    end
  end

  always_ff @(posedge rd_clk) begin
    if (ram_re) begin
      rd_word <= mem[rd_ptr[8:0]];
    end
  end

  assign A_DO = rd_word[39:0];
  assign B_DO = rd_word[79:40];

  assign A_ECC_1B_ERR = 1'b0;
  assign B_ECC_1B_ERR = 1'b0;
  assign A_ECC_2B_ERR = 1'b0;
  assign B_ECC_2B_ERR = 1'b0;

endmodule
