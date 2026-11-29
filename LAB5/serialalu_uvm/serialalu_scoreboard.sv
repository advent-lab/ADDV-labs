// Compares observed DUT results against expected sums predicted from inputs.
`uvm_analysis_imp_decl(_expected)
`uvm_analysis_imp_decl(_observed)

class serialalu_scoreboard extends uvm_scoreboard;
	`uvm_component_utils(serialalu_scoreboard)

	uvm_analysis_export #(serialalu_transaction) expected_export;
	uvm_analysis_export #(serialalu_transaction) observed_export;

	uvm_tlm_analysis_fifo #(serialalu_transaction) expected_fifo;
	uvm_tlm_analysis_fifo #(serialalu_transaction) observed_fifo;

	serialalu_transaction expected_transaction;
	serialalu_transaction observed_transaction;

	function new(string name, uvm_component parent);
		super.new(name, parent);

		expected_transaction = new("expected_transaction");
		observed_transaction = new("observed_transaction");
	endfunction: new

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		expected_export = new("expected_export", this);
		observed_export = new("observed_export", this);

		expected_fifo = new("expected_fifo", this);
		observed_fifo = new("observed_fifo", this);
	endfunction: build_phase

	function void connect_phase(uvm_phase phase);
		// Buffer each monitor stream until a matching pair is available.
		expected_export.connect(expected_fifo.analysis_export);
		observed_export.connect(observed_fifo.analysis_export);
	endfunction: connect_phase

	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		forever begin
			expected_fifo.get(expected_transaction);
			observed_fifo.get(observed_transaction);
			
			compare();
		end
	endtask: run_phase

	virtual function void compare();
		if(expected_transaction.result == observed_transaction.result) begin
			`uvm_info("compare", {"Test: OK!"}, UVM_LOW);
		end else begin
			`uvm_info("compare", {"Test: Fail!"}, UVM_LOW);
		end
	endfunction: compare
endclass: serialalu_scoreboard
