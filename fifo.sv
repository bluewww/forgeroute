// Copyright 2026 bluewww
// SPDX-License-Identifier: MIT

module sync_fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 8
) (
    input  logic                    clk,
    input  logic                    resetn,
    input  logic                    wr_en,
    input  logic [DATA_WIDTH-1:0]   wr_data,
    input  logic                    rd_en,
    output logic [DATA_WIDTH-1:0]   rd_data,
    output logic                    full,
    output logic                    empty,
    output logic [$clog2(DEPTH):0]  count
);
  logic [$clog2(DEPTH):0] wr_ptr_q, wr_ptr_d, rd_ptr_q, rd_ptr_d;
  logic [DATA_WIDTH-1:0] mem_q [DEPTH-1:0], mem_d [DEPTH-1:0];
  logic [DATA_WIDTH-1:0] rd_data_q, rd_data_d;

  assign count = wr_ptr_q - rd_ptr_q;
  assign empty = count == 0;
  assign full = count == DEPTH;

  assign rd_data = rd_data_q;

  // note this fifo only works when DEPTH is a power of two

  // write path
  always_comb begin
    for (int i = 0; i < DEPTH; i++)
      mem_d[i] = mem_q[i];

    wr_ptr_d = wr_ptr_q;

    if (wr_en && !full) begin
      mem_d[wr_ptr_q[$clog2(DEPTH)-1:0]] = wr_data;
      wr_ptr_d = wr_ptr_q + 1;
    end
  end

  // read path
  always_comb begin
    rd_ptr_d = rd_ptr_q;
    rd_data_d = rd_data_q;
    if (rd_en && !empty) begin
      rd_data_d = mem_q[rd_ptr_q[$clog2(DEPTH)-1:0]];
      rd_ptr_d = rd_ptr_q + 1;
    end
  end

  always_ff @(posedge clk) begin
    if (~resetn) begin
      wr_ptr_q <= '0;
      rd_ptr_q <= '0;
      rd_data_q <= '0;
      for (int i = 0; i < DEPTH; i++)
        mem_q[i] <= '0;
    end else begin
      for (int i = 0; i < DEPTH; i++)
        mem_q[i] <= mem_d[i];
      wr_ptr_q <= wr_ptr_d;
      rd_ptr_q <= rd_ptr_d;
      rd_data_q <= rd_data_d;
    end
  end
endmodule
