// Builds the verification agent and scoreboard and connects their analysis ports.
class serialalu_env extends uvm_env;
	`uvm_component_utils(serialalu_env)

	serialalu_agent sa_agent;
	serialalu_scoreboard sa_sb;

	function new(string name, uvm_component parent);
		super.new(name, parent);
	endfunction: new

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		sa_agent	= serialalu_agent::type_id::create(.name("sa_agent"), .parent(this));
		sa_sb		= serialalu_scoreboard::type_id::create(.name("sa_sb"), .parent(this));
	endfunction: build_phase

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		sa_agent.expected_ap.connect(sa_sb.expected_export);
		sa_agent.observed_ap.connect(sa_sb.observed_export);
	endfunction: connect_phase
endclass: serialalu_env
