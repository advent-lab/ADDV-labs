`include "serialalu_pkg.sv"
`include "serialalu.sv"
`include "serialalu_if.sv"

// Instantiates the DUT/interface and configures the clock, reset, and UVM test.
module serialalu_tb_top;
	import uvm_pkg::*;

	//Interface declaration
	serialalu_if vif();
	logic clk = 1'b0;

	//Connects the Interface to the DUT
	serialalu dut(vif.sig_clock,
			vif.sig_reset_n,
			vif.sig_en_i,
			vif.sig_ina,
			vif.sig_inb,
			vif.sig_en_o,
			vif.sig_out);

	initial begin
		// Make the virtual interface available to the UVM driver and monitors.
		//Registers the Interface in the configuration block so that other
		//blocks can use it
		uvm_resource_db#(virtual serialalu_if)::set
			(.scope("ifs"), .name("serialalu_if"), .val(vif));
		uvm_config_db#(int)::set(null, "*", "recording_detail", UVM_FULL);

		//Executes the test
		run_test();
	end

	//Clock generation
	initial forever #5 clk = ~clk;
	always_comb vif.sig_clock = clk;

	// Hold synchronous reset for two rising edges, then release on a falling edge.
	initial begin
		vif.sig_reset_n = 1'b0;
		repeat (2) @(posedge vif.sig_clock);
		@(negedge vif.sig_clock);
		vif.sig_reset_n = 1'b1;
	end

	initial begin
		//$fsdbDumpfile("novas.fsdb");
		//$fsdbDumpvars(0, serialalu_tb_top);
		$dumpfile("waves.vcd");
		$dumpvars(0, serialalu_tb_top);
	end

endmodule
