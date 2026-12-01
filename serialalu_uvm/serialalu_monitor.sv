// Samples registered outputs after their posedge updates and publishes the result.
class serialalu_output_monitor extends uvm_monitor;
	`uvm_component_utils(serialalu_output_monitor)

	uvm_analysis_port#(serialalu_transaction) observed_ap;

	virtual serialalu_if vif;

	function new(string name, uvm_component parent);
		super.new(name, parent);
	endfunction: new

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		void'(uvm_resource_db#(virtual serialalu_if)::read_by_name
			(.scope("ifs"), .name("serialalu_if"), .val(vif)));
		observed_ap = new(.name("observed_ap"), .parent(this));
	endfunction: build_phase

	task run_phase(uvm_phase phase);
		integer result_bit_count = 0, output_capture_state = 0;

		serialalu_transaction observed_transaction;

		forever begin
			@(negedge vif.sig_clock)
			begin
				if (!vif.sig_reset_n) begin
					output_capture_state = 0;
					result_bit_count = 0;
					observed_transaction = null;
				end
				else begin
					if(vif.sig_en_o==1'b1)
					begin
						observed_transaction = serialalu_transaction::type_id::create
							(.name("observed_transaction"), .contxt(get_full_name()));
						output_capture_state = 3;
					end

					if(output_capture_state==3)
					begin
						observed_transaction.result = observed_transaction.result << 1;
						observed_transaction.result[0] = vif.sig_out;

						result_bit_count = result_bit_count + 1;

						if(result_bit_count==3)
						begin
							output_capture_state = 0;
							result_bit_count = 0;

							// Publish the three serial output bits as one transaction.
							observed_ap.write(observed_transaction);
						end
					end
				end
			end
		end
	endtask: run_phase
endclass: serialalu_output_monitor

// Samples input operands, predicts their sum, and tracks input coverage.
class serialalu_input_monitor extends uvm_monitor;
	`uvm_component_utils(serialalu_input_monitor)

	uvm_analysis_port#(serialalu_transaction) expected_ap;

	virtual serialalu_if vif;

	serialalu_transaction expected_transaction;

	// Coverage
	//NOTE: Verilator doesn't support coverpoint referencing enclosing class member.
	//So, we can't have this style of coverpoints: txn.operand_b.
	//So, we have to pass the variables to cover to the sample().
	covergroup serialalu_cg with function sample(
		bit [1:0] sampled_operand_a,
		bit [1:0] sampled_operand_b
	);
		operand_a_cp: coverpoint sampled_operand_a;
		operand_b_cp: coverpoint sampled_operand_b;
		cross operand_a_cp, operand_b_cp;
	endgroup: serialalu_cg

	function new(string name, uvm_component parent);
		super.new(name, parent);
		serialalu_cg = new;
	endfunction: new

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		void'(uvm_resource_db#(virtual serialalu_if)::read_by_name
			(.scope("ifs"), .name("serialalu_if"), .val(vif)));
		expected_ap = new(.name("expected_ap"), .parent(this));
	endfunction: build_phase

	task run_phase(uvm_phase phase);
		integer operand_bit_count = 0, input_capture_state = 0;

		forever begin
			@(posedge vif.sig_clock)
			begin
				if (!vif.sig_reset_n) begin
					input_capture_state = 0;
					operand_bit_count = 0;
					expected_transaction = null;
				end
				else begin
					if(vif.sig_en_i==1'b1)
					begin
						expected_transaction = serialalu_transaction::type_id::create
							(.name("expected_transaction"), .contxt(get_full_name()));
						input_capture_state = 1;
						expected_transaction.operand_a = 2'b00;
						expected_transaction.operand_b = 2'b00;
						expected_transaction.result = 3'b000;
					end

					if(input_capture_state==1)
					begin
						expected_transaction.operand_a = expected_transaction.operand_a << 1;
						expected_transaction.operand_b = expected_transaction.operand_b << 1;

						expected_transaction.operand_a[0] = vif.sig_ina;
						expected_transaction.operand_b[0] = vif.sig_inb;

						operand_bit_count = operand_bit_count + 1;

						if(operand_bit_count==2)
						begin
							input_capture_state = 0;
							operand_bit_count = 0;

							// Predict the expected sum from the captured input bits.
							predictor();

							serialalu_cg.sample(
								expected_transaction.operand_a,
								expected_transaction.operand_b
							);

							//Send the transaction to the analysis port
							expected_ap.write(expected_transaction);
						end
					end
				end
			end
		end
	endtask: run_phase

	virtual function void predictor();
		expected_transaction.result =
			expected_transaction.operand_a + expected_transaction.operand_b;
	endfunction: predictor
endclass: serialalu_input_monitor
