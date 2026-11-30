module coverage_examples;
	typedef enum logic [1:0] {
		CMD_READ,
		CMD_WRITE,
		CMD_IDLE,
		CMD_CONTROL
	} cmd_t;

	covergroup address_cmd_cg with function sample(
		bit [7:0] sampled_addr,
		cmd_t sampled_cmd
	);
		addr_cp: coverpoint sampled_addr {
			bins low = {[1:63]};
			bins med = {[64:127]};
			bins high = {[128:254]};
			ignore_bins ig = {255};
			illegal_bins zero = {0};
		}

		cmd_cp: coverpoint sampled_cmd;
		addr_cmd_cross: cross addr_cp, cmd_cp;
	endgroup: address_cmd_cg

	address_cmd_cg address_cmd_coverage = new;

	initial begin
		address_cmd_coverage.sample(8'd1, CMD_READ);
		address_cmd_coverage.sample(8'd64, CMD_WRITE);
		address_cmd_coverage.sample(8'd128, CMD_IDLE);
		address_cmd_coverage.sample(8'd254, CMD_CONTROL);
		address_cmd_coverage.sample(8'd255, CMD_READ);

		$finish;
	end
endmodule
