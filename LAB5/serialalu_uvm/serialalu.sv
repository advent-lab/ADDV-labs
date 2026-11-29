// Serially accumulates two 2-bit operands and shifts the 3-bit sum to out.
// rst_n is an active-low synchronous reset.
module serialalu(
	input logic clk,
	input logic rst_n,
	input logic en_i,
	input logic ina,
	input logic inb,
	output logic en_o,
	output logic out
);
	typedef enum logic [1:0] {
		STATE_IDLE = 2'd0,
		STATE_READ_SECOND = 2'd1,
		STATE_OUTPUT = 2'd2
	} state_t;
	int counter;
	state_t state;
	logic [1:0] temp_a, temp_b;
	logic [2:0] temp_out;

	// All registers update together on the clock edge using nonblocking assignments.
	always_ff @(posedge clk) begin
		if (!rst_n) begin
			counter <= 0;
			state <= STATE_IDLE;
			temp_a <= 2'b00;
			temp_b <= 2'b00;
			temp_out <= 3'b000;
			en_o <= 1'b0;
			out <= 1'b0;
		end
		else begin
			case (state)
				STATE_IDLE: begin
					if (en_i) begin
						temp_a <= {temp_a[0], ina};
						temp_b <= {temp_b[0], inb};
						counter <= counter + 1;
						state <= STATE_READ_SECOND;
					end
				end

				STATE_READ_SECOND: begin
					temp_a <= {temp_a[0], ina};
					temp_b <= {temp_b[0], inb};
					counter <= counter + 1;

					if (counter + 1 == 2) begin
						temp_out <= {temp_a[0], ina} + {temp_b[0], inb};
						state <= STATE_OUTPUT;
					end
				end

				STATE_OUTPUT: begin
					out <= temp_out[2];
					temp_out <= {temp_out[1:0], 1'b0};
					counter <= counter + 1;

					if (counter + 1 == 3)
						en_o <= 1'b1;
					if (counter + 1 == 4)
						en_o <= 1'b0;

					if (counter + 1 == 6) begin
						counter <= 0;
						out <= 1'b0;
						state <= STATE_IDLE;
					end
				end
			endcase
		end
	end
endmodule
