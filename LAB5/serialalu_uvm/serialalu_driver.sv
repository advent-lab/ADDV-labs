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
		drive();
	endtask: run_phase

	virtual task drive();
		serialalu_transaction transaction;
		bit [1:0] operand_a_shift, operand_b_shift;
		integer cycle_count = 0, driver_state = 0;
		vif.sig_ina = 1'b0;
		vif.sig_inb = 1'b0;
		vif.sig_en_i = 1'b0;
		// Do not begin a transaction until the top-level reset has been released.
		wait (vif.sig_reset_n === 1'b1);

		forever begin
			if(cycle_count==0)
			begin
				seq_item_port.get_next_item(transaction);
				operand_a_shift = transaction.operand_a;
				operand_b_shift = transaction.operand_b;
			end

			@(posedge vif.sig_clock)
			begin
				if(cycle_count==0)
				begin
					vif.sig_en_i = 1'b1;
					driver_state = 1;
				end

				if(cycle_count==1)
				begin
					vif.sig_en_i = 1'b0;
				end

				case(driver_state)
					1: begin
						// Send the most-significant operand bit first.
						vif.sig_ina = operand_a_shift[1];
						vif.sig_inb = operand_b_shift[1];

						operand_a_shift = operand_a_shift << 1;
						operand_b_shift = operand_b_shift << 1;
						
						cycle_count = cycle_count + 1;
						if(cycle_count==2) driver_state = 2;
					end

					2: begin
						vif.sig_ina = 1'b0;
						vif.sig_inb = 1'b0;
						cycle_count = cycle_count + 1;

						if(cycle_count==6)
						begin
							cycle_count = 0;
							driver_state = 0;
							seq_item_port.item_done();
						end
					end
				endcase
			end
		end
	endtask: drive
endclass: serialalu_driver
