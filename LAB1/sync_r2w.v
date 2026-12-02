// Source: C. E. Cummings, "Simulation and Synthesis Techniques for Asynchronous
//         FIFO Design", SNUG San Jose 2002, Rev 1.2 -- Example 4
// Read-clock domain to write-clock domain synchronizer

module sync_r2w #(parameter ADDRSIZE = 4)
  (output reg [ADDRSIZE:0] wq2_rptr,
   input      [ADDRSIZE:0] rptr,
   input                   wclk, wrst_n);

  reg [ADDRSIZE:0] wq1_rptr;

  always @(posedge wclk or negedge wrst_n)
    if (!wrst_n) {wq2_rptr,wq1_rptr} <= 0;
    else         {wq2_rptr,wq1_rptr} <= {wq1_rptr,rptr};

endmodule
