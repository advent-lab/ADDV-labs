// Source: C. E. Cummings, "Simulation and Synthesis Techniques for Asynchronous
//         FIFO Design", SNUG San Jose 2002, Rev 1.2 -- Example 5
// Write-clock domain to read-clock domain synchronizer

module sync_w2r #(parameter ADDRSIZE = 4)
  (output reg [ADDRSIZE:0] rq2_wptr,
   input      [ADDRSIZE:0] wptr,
   input                   rclk, rrst_n);

  reg [ADDRSIZE:0] rq1_wptr;

  always @(posedge rclk or negedge rrst_n)
    if (!rrst_n) {rq2_wptr,rq1_wptr} <= 0;
    else         {rq2_wptr,rq1_wptr} <= {rq1_wptr,wptr};

endmodule
