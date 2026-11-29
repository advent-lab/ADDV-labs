`timescale 1ns/1ps

// UVM-free smoke test for the serial ALU, intended for Icarus Verilog.
module serialalu_iverilog_tb;
	reg clk = 1'b0;
	reg rst_n = 1'b0;
	reg en_i = 1'b0;
	reg ina = 1'b0;
	reg inb = 1'b0;
	wire en_o;
	wire out;

	serialalu dut(clk, rst_n, en_i, ina, inb, en_o, out);

	initial forever #5 clk = ~clk;

	initial begin
		$dumpfile("waves.vcd");
		$dumpvars(0, serialalu_iverilog_tb);

		// Apply the synchronous reset for two rising clock edges.
		repeat (2) @(negedge clk);
		rst_n = 1'b1;

		// Send 01 and 10 serially; their expected sum is 3'b011.
		@(negedge clk);
		en_i = 1'b1;
		ina = 1'b0;
		inb = 1'b1;

		@(negedge clk);
		en_i = 1'b0;
		ina = 1'b1;
		inb = 1'b0;

		@(negedge clk);
		ina = 1'b0;
		inb = 1'b0;

		wait (en_o === 1'b1);
		@(negedge clk);
		if (out !== 1'b0)
			$fatal(1, "Expected the first result bit to be 0");

		@(negedge clk);
		if (out !== 1'b1)
			$fatal(1, "Expected the second result bit to be 1");

		@(negedge clk);
		if (out !== 1'b1)
			$fatal(1, "Expected the third result bit to be 1");

		@(negedge clk);
		if (out !== 1'b0)
			$fatal(1, "Expected the serial output to return to 0");

		$display("Icarus serial ALU smoke test passed");
		$finish;
	end
endmodule
