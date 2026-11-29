// Groups the sequencer, driver, and both input/output monitors into one agent.
class serialalu_agent extends uvm_agent;
	`uvm_component_utils(serialalu_agent)

	uvm_analysis_port#(serialalu_transaction) observed_ap;
	uvm_analysis_port#(serialalu_transaction) expected_ap;

	serialalu_sequencer		sa_seqr;
	serialalu_driver		sa_drvr;
	serialalu_output_monitor	output_mon;
	serialalu_input_monitor	input_mon;

	function new(string name, uvm_component parent);
		super.new(name, parent);
	endfunction: new

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		observed_ap = new(.name("observed_ap"), .parent(this));
		expected_ap = new(.name("expected_ap"), .parent(this));

		sa_seqr		= serialalu_sequencer::type_id::create(.name("sa_seqr"), .parent(this));
		sa_drvr		= serialalu_driver::type_id::create(.name("sa_drvr"), .parent(this));
		output_mon = serialalu_output_monitor::type_id::create(.name("output_mon"), .parent(this));
		input_mon = serialalu_input_monitor::type_id::create(.name("input_mon"), .parent(this));
	endfunction: build_phase

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		
		// Route stimulus from the sequencer and observations to the environment.
		sa_drvr.seq_item_port.connect(sa_seqr.seq_item_export);
		output_mon.observed_ap.connect(observed_ap);
		input_mon.expected_ap.connect(expected_ap);
	endfunction: connect_phase
endclass: serialalu_agent
