// Copyright 2026 bluewww
// SPDX-License-Identifier: MIT

module reg_file (
    input logic [7:0] din,
    input logic [2:0] addr,
    input logic wr,
    input logic rd,
    input logic clk,
    input logic resetn,
    output logic [7:0] dout,
    output logic error
);
  logic [7:0][7:0] regs_q, regs_d;
  logic error_q, error_d;
  logic [7:0] dout_d;

  always_comb begin : wr_rd_g
    regs_d = regs_q;
    dout_d = '0;
    error_d = 1'b0;

    if (rd && wr) begin
      error_d = 1'b1;
      dout_d = '0;
    end else if (wr) begin
      regs_d[addr] = din;
    end else if (rd) begin
      dout_d = regs_q[addr];
    end
  end

  always_ff @(posedge clk) begin
    if (!resetn) begin
      regs_q <= '0;
      error_q <= '0;
      dout <= '0;
    end else begin
      regs_q = regs_d;
      error_q <= error_d;
      dout <= dout_d;
    end
  end

  assign error = error_q;
endmodule
