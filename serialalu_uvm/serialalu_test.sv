// Creates the environment and runs the randomized serialalu sequence.
class serialalu_test extends uvm_test;
		`uvm_component_utils(serialalu_test)

		serialalu_env env;

		function new(string name, uvm_component parent);
			super.new(name, parent);
		endfunction: new

		function void build_phase(uvm_phase phase);
			super.build_phase(phase);
			env = serialalu_env::type_id::create(.name("env"), .parent(this));
		endfunction: build_phase

		function void end_of_elaboration_phase(uvm_phase phase);
			super.end_of_elaboration_phase(phase);
			uvm_top.print_topology();
		endfunction: end_of_elaboration_phase

		task run_phase(uvm_phase phase);
			serialalu_sequence stimulus_sequence;

			// Keep the test alive until every generated item has been driven.
			phase.raise_objection(.obj(this));
				stimulus_sequence = serialalu_sequence::type_id::create(
					.name("stimulus_sequence"), .contxt(get_full_name()));
				assert(stimulus_sequence.randomize());
				stimulus_sequence.start(env.agent.sequencer);
			phase.drop_objection(.obj(this));
		endtask: run_phase
endclass: serialalu_test
