// Drives each sequence item as a start pulse followed by two serial input bits.
class serialalu_driver extends uvm_driver#(serialalu_transaction);
	`uvm_component_utils(serialalu_driver)

	virtual serialalu_if vif;

	function new(string name, uvm_component parent);
		super.new(name, parent);
	endfunction: new

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		void'(uvm_resource_db#(virtual serialalu_if)::read_by_name
			(.scope("ifs"), .name("serialalu_if"), .val(vif)));
	endfunction: build_phase

	task run_phase(uvm_phase phase);
		serialalu_transaction transaction;

		vif.sig_ina <= 1'b0;
		vif.sig_inb <= 1'b0;
		vif.sig_en_i <= 1'b0;

		// Do not begin a transaction until the top-level reset has been released.
		wait (vif.sig_reset_n === 1'b1);

		forever begin
			seq_item_port.get_next_item(transaction);
			drive_transaction(transaction);
			seq_item_port.item_done();
		end
	endtask: run_phase

	virtual task drive_transaction(serialalu_transaction transaction);
		bit [1:0] operand_a_shift, operand_b_shift;
		operand_a_shift = transaction.operand_a;
		operand_b_shift = transaction.operand_b;

		// Send the two operand bits, MSB first, with en_i asserted for the first.
		@(negedge vif.sig_clock);
		vif.sig_en_i <= 1;
		vif.sig_ina <= operand_a_shift[1];
		vif.sig_inb <= operand_b_shift[1];

		@(negedge vif.sig_clock);
		vif.sig_en_i <= 0;
		vif.sig_ina <= operand_a_shift[0];
		vif.sig_inb <= operand_b_shift[0];

		// Allow the DUT to finish shifting its result and return to idle.
		repeat (4) begin
			@(negedge vif.sig_clock);
			vif.sig_ina <= 1'b0;
			vif.sig_inb <= 1'b0;
		end
	endtask: drive_transaction
endclass: serialalu_driver
