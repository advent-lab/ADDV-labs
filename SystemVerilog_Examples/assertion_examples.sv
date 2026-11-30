module assertion_examples;
	logic clk = 1'b0;
	logic reset_n = 1'b0;
	logic req = 1'b0;
	logic grant = 1'b0;
	logic [7:0] payload = '0;
	logic match_req = 1'b0;
	logic match_ready = 1'b0;
	logic [7:0] match_data = '0;
	logic [7:0] match_wdata = '0;
	logic match_req_d = 1'b0;
	logic [7:0] match_data_saved = '0;
	logic sig1 = 1'b0;
	logic sig2 = 1'b0;
	logic x = 1'b0;
	logic y = 1'b0;
	logic [3:0] onehot_data = 4'b0001;

	always #5 clk = ~clk;

	assert property (@(posedge clk) disable iff (!reset_n)
		grant |-> req)
	else $error("grant asserted without req");

	assert property (@(posedge clk) disable iff (!reset_n)
		req && !grant |=> req)
	else $error("req was not held while waiting for grant");

	assert property (@(posedge clk) disable iff (!reset_n)
		req && !grant |=> $stable(payload))
	else $error("payload changed while req was waiting for grant");

	// Save one outstanding request's data for comparison across the response window.
	always_ff @(posedge clk) begin
		if (!reset_n) begin
			match_req_d <= 1'b0;
			match_data_saved <= '0;
		end
		else begin
			match_req_d <= match_req;
			if (match_req && !match_req_d)
				match_data_saved <= match_data;
		end
	end

	property match_value;
		@(posedge clk) disable iff (!reset_n)
			$rose(match_req)
			|-> ##[10:20] (match_ready && match_wdata == match_data_saved);
	endproperty: match_value

	assert property (match_value)
	else $error("matching ready/data response was not observed");

	// Use a single clocking event for broader simulator compatibility.
	property myprop;
		@(posedge clk) disable iff (x > y)
			$rose(sig1) |=> $fell(sig2) ##1 !sig1;
	endproperty: myprop

	assert property (myprop)
	else $error("sig1/sig2 transition sequence was violated");

	property onehot_and_valid(logic [3:0] mysig);
		@(posedge clk)
			(!$isunknown(mysig) && ($countones(mysig) == 1));
	endproperty: onehot_and_valid

	assert property (onehot_and_valid(onehot_data))
	else $error("onehot_data must be known and one-hot");

	initial begin
		#12 reset_n = 1'b1;

		@(negedge clk);
		req = 1'b1;
		payload = 8'hA5;

		repeat (2) @(negedge clk);
		grant = 1'b1;

		@(negedge clk);
		req = 1'b0;
		grant = 1'b0;

		@(negedge clk);
		match_req = 1'b1;
		match_data = 8'h3C;
		sig1 = 1'b1;
		sig2 = 1'b1;

		@(negedge clk);
		match_req = 1'b0;
		sig2 = 1'b0;

		@(negedge clk);
		sig1 = 1'b0;

		repeat (8) @(negedge clk);
		match_wdata = 8'h3C;
		match_ready = 1'b1;

		@(negedge clk);
		match_ready = 1'b0;

		repeat (3) @(negedge clk);
		$finish;
	end
endmodule
