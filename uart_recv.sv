// Copyright 2026 bluewww
// SPDX-License-Identifier: MIT

module uart_rx #(
    parameter CLK_FREQ  = 50_000_000,
    parameter BAUD_RATE = 115_200,
    parameter DATA_BITS = 8
) (
    input  logic                  clk,
    input  logic                  resetn,
    input  logic                  rx,
    output logic [DATA_BITS-1:0]  rx_data,
    output logic                  rx_valid,
    output logic                  frame_error
);

  parameter int unsigned SAMPLE_CLK_RATE = CLK_FREQ/BAUD_RATE;
  parameter int unsigned SAMPLE_BITS = $clog2(SAMPLE_CLK_RATE);
  parameter int unsigned FRAME_BITS = $clog2(DATA_BITS);

  logic [SAMPLE_BITS-1:0] sample_cnt_q, sample_cnt_d;
  logic [FRAME_BITS-1:0] frame_cnt_q, frame_cnt_d;
  logic [DATA_BITS-1:0] shift_q;

  typedef enum logic [1:0] {
    IDLE, START, DATA, STOP
  } state_t;

  state_t state_q, state_d;

  always_ff @(posedge clk) begin
    if (!resetn) begin
      sample_cnt_q <= '0;
      frame_cnt_q <= '0;
      shift_q <= '0;
      state_q <= IDLE;
      rx_data <= '0;
      rx_valid <= 1'b0;
      frame_error <= 1'b0;
    end else begin
      unique case (state_q)
        IDLE: begin
          sample_cnt_q <= '0;
          frame_cnt_q <= '0;
          rx_valid <= 1'b0;
          frame_error <= 1'b0;
          if (!rx)
            state_q <= START;
        end

        START: begin
          sample_cnt_q <= sample_cnt_q + 1;
          if (sample_cnt_q >= SAMPLE_CLK_RATE/2-1) begin //sample in middle
            sample_cnt_q <= '0;
            if (!rx)
              state_q <= DATA;  // good, proceed
            else
              state_q <= IDLE;  // something went wrong
          end
        end

        DATA: begin
          sample_cnt_q <= sample_cnt_q + 1;
          if (sample_cnt_q >= SAMPLE_CLK_RATE - 1) begin // sample data in middle
            sample_cnt_q <= '0;
            frame_cnt_q <= frame_cnt_q + 1;
            shift_q[frame_cnt_q] = rx;

            if (frame_cnt_q == DATA_BITS-1) begin
              frame_cnt_q <= '0;
              state_q <= STOP;
            end
          end
        end

        STOP: begin
          sample_cnt_q <= sample_cnt_q + 1;
          if (sample_cnt_q >= SAMPLE_CLK_RATE - 1) begin
            sample_cnt_q <= '0;
            state_q <= IDLE;
            if (rx) begin
              rx_data <= shift_q;
              rx_valid <= 1'b1;
            end else begin
              frame_error <= 1'b1;
            end
          end
        end

        default: begin
          state_q <= IDLE;
        end
      endcase
    end
  end
endmodule
