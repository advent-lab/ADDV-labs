// DUT-facing signals shared by the testbench and UVM components.
interface serialalu_if;
	logic		sig_clock;
	logic		sig_reset_n; // Active-low synchronous reset.
	logic		sig_ina;
	logic		sig_inb;
	logic		sig_en_i;

	logic		sig_out;
	logic		sig_en_o;
endinterface: serialalu_if
