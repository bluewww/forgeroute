// Copyright 2026 bluewww
// SPDX-License-Identifier: MIT

module round_robin_arbiter #(
    parameter N = 4
) (
    input  logic         clk,
    input  logic         resetn,
    input  logic [N-1:0] req,
    output logic [N-1:0] grant,
    output logic         valid
);

  logic [$clog2(N)-1:0] prio_q;

  // idea: find first bit set starting from the prio position
  // we can duplicate the requester array to not have to fiddle with wrapping logic and shift it accordingly
  logic [2*N-1:0] dup_req;
  assign dup_req = {req, req} >> prio_q;

  logic [$clog2(N)-1:0]   findex, grant_next;
  logic                   ffound;

//  logic [N-1:0] shift_grant;
//  logic [2*N-1:0] rot_grant;

  assign grant_next = findex + prio_q;

//  always_comb begin
//    shift_grant = '0;
//    shift_grant[findex] = 1'b1;
//    rot_grant = {shift_grant, shift_grant} << prio_q;
//  end

  // naive find first set
  always_comb begin
    findex = '0;
    ffound = 1'b0;
    for (int i = 0; i < N; i++) begin
      if (!ffound && dup_req[i]) begin
        findex = i[$clog2(N)-1:0];
        ffound = 1'b1;
      end
    end
  end

  always_ff @(posedge clk) begin
    if (!resetn) begin
      prio_q <= '0;
      grant <= '0;
      valid <= '0;
    end else begin
      grant <= '0;
      if (ffound) begin
        // easy solution
        grant[grant_next] <= '1;
        // rotate back and forth solution
        //grant <= rot_grant[2*N-1:N];
        valid <= '1;
        prio_q <= (grant_next == $clog2(N)'(N-1)) ? '0 : grant_next + 1;
      end
    end
  end
endmodule
