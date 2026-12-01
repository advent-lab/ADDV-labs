// Groups the sequencer, driver, and both input/output monitors into one agent.
class serialalu_agent extends uvm_agent;
	`uvm_component_utils(serialalu_agent)

	uvm_analysis_port#(serialalu_transaction) observed_ap;
	uvm_analysis_port#(serialalu_transaction) expected_ap;

	serialalu_sequencer sequencer;
	serialalu_driver driver;
	serialalu_output_monitor output_monitor;
	serialalu_input_monitor input_monitor;

	function new(string name, uvm_component parent);
		super.new(name, parent);
	endfunction: new

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		observed_ap = new(.name("observed_ap"), .parent(this));
		expected_ap = new(.name("expected_ap"), .parent(this));

		sequencer = serialalu_sequencer::type_id::create(.name("sequencer"), .parent(this));
		driver = serialalu_driver::type_id::create(.name("driver"), .parent(this));
		output_monitor = serialalu_output_monitor::type_id::create(
			.name("output_monitor"), .parent(this));
		input_monitor = serialalu_input_monitor::type_id::create(
			.name("input_monitor"), .parent(this));
	endfunction: build_phase

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		
		// Route stimulus from the sequencer and observations to the environment.
		driver.seq_item_port.connect(sequencer.seq_item_export);
		output_monitor.observed_ap.connect(observed_ap);
		input_monitor.expected_ap.connect(expected_ap);
	endfunction: connect_phase
endclass: serialalu_agent
