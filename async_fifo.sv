// Copyright 2026 bluewww
// SPDX-License-Identifier: MIT

module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 16
)(
    input  logic                  wr_clk,
    input  logic                  wr_rst_n,
    input  logic                  wr_en,
    input  logic [DATA_WIDTH-1:0] wr_data,
    output logic                  wr_full,
    input  logic                  rd_clk,
    input  logic                  rd_rst_n,
    input  logic                  rd_en,
    output logic [DATA_WIDTH-1:0] rd_data,
    output logic                  rd_empty
);

  logic [DEPTH-1:0][DATA_WIDTH-1:0] mem_q;

  // wr clock domain
  logic [$clog2(DEPTH):0] wr_ptr_q, wr_ptr_gray_q,
                          wsync1_rd_ptr_q, wsync2_rd_ptr_q, wcount;

  // rd clock domain
  logic [$clog2(DEPTH):0] rd_ptr_q, rd_ptr_gray_q,
                          rsync1_wr_ptr_q, rsync2_wr_ptr_q, rcount;

  assign wcount = gray2bin(wr_ptr_gray_q) - gray2bin(wsync2_rd_ptr_q);
  assign rcount = gray2bin(rd_ptr_gray_q) - gray2bin(rsync2_wr_ptr_q);


  function automatic logic [$clog2(DEPTH):0] bin2gray (input logic [$clog2(DEPTH):0] bin);
    bin2gray = (bin >> 1) ^ bin;
  endfunction

  function automatic logic [$clog2(DEPTH):0] gray2bin (input logic [$clog2(DEPTH):0] gray);
    logic [$clog2(DEPTH):0] bin;
    bin = gray;
    for (int i = 1; i <= $clog2(DEPTH); i++) begin
        bin = bin ^ (gray >> i);
    end
    gray2bin = bin;
  endfunction


  always_ff @(posedge wr_clk, negedge wr_rst_n) begin
    if (!wr_rst_n) begin
      wr_ptr_q <= '0;
      wr_ptr_gray_q <= '0;
      wsync1_rd_ptr_q <= '0;
      wsync2_rd_ptr_q <= '0;
      wr_full <= '0;
    end else begin
      wr_ptr_gray_q <= bin2gray (wr_ptr_q);
      if (wr_en && !wr_full) begin
        mem_q[wr_ptr_q] <= wr_data;
        wr_ptr_q <= wr_ptr_q + 1;
        wr_ptr_gray_q <= bin2gray (wr_ptr_q + 1);
      end
      wsync1_rd_ptr_q <= rd_ptr_gray_q;
      wsync2_rd_ptr_q <= wsync1_rd_ptr_q;
      wr_full <= wcount == DEPTH;
    end
  end

  always_ff @(posedge rd_clk, negedge rd_rst_n) begin
    if (!rd_rst_n) begin
      rd_ptr_q <= '0;
      rd_data <= '0;
      rd_ptr_gray_q <= '0;
      rsync1_wr_ptr_q <= '0;
      rsync2_wr_ptr_q <= '0;
      rd_empty <= '1;
    end else begin
      rd_ptr_gray_q <= bin2gray (rd_ptr_q);
      if (rd_en && !rd_empty) begin
        rd_data <= mem_q[rd_ptr_q];
        rd_ptr_q <= rd_ptr_q + 1;
        rd_ptr_gray_q <= bin2gray (rd_ptr_q + 1);
      end
      rsync1_wr_ptr_q <= wr_ptr_gray_q;
      rsync2_wr_ptr_q <= rsync1_wr_ptr_q;
      rd_empty <= rcount == 0;
    end
  end
endmodule
