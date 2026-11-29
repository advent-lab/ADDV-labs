// DUT-facing signals shared by the testbench and UVM components.
interface serialalu_if;
	logic		sig_clock;
	logic		sig_reset_n; // Active-low synchronous reset.
	logic		sig_ina;
	logic		sig_inb;
	logic		sig_en_i;

	logic		sig_out;
	logic		sig_en_o;

	property p_en_o_one_cycle;
		@(posedge sig_clock) disable iff (!sig_reset_n)
			sig_en_o |=> !sig_en_o;
	endproperty: p_en_o_one_cycle

	assert property (p_en_o_one_cycle)
		else $error("sig_en_o stayed high for more than one cycle");

	property p_start_to_en_o_latency;
		@(posedge sig_clock) disable iff (!sig_reset_n)
			sig_en_i |-> ##3 sig_en_o;
	endproperty: p_start_to_en_o_latency

	assert property (p_start_to_en_o_latency)
		else $error("sig_en_o did not assert three cycles after sig_en_i");

	property p_reset_clears_outputs;
		@(posedge sig_clock)
			!sig_reset_n |=> (!sig_en_o && !sig_out);
	endproperty: p_reset_clears_outputs

	assert property (p_reset_clears_outputs)
		else $error("Outputs were not cleared by reset");
endinterface: serialalu_if
