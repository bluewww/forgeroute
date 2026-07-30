// Copyright 2026 bluewww
// SPDX-License-Identifier: MIT

module edge_detector (
    input  logic clk,
    input  logic resetn,
    input  logic din,
    output logic dout
);

  logic [1:0] edge_q;

  always_ff @(posedge clk, negedge resetn) begin
    if (~resetn) begin
      edge_q <= '0;
    end else begin
      edge_q[0] <= din;
      edge_q[1] <= edge_q[0];
    end
  end

  assign dout = edge_q[0] & ~edge_q[1];

endmodule
