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
	int cycle_count;
	state_t state;
	logic [1:0] operand_a_shift, operand_b_shift;
	logic [2:0] result_shift;

	// All registers update together on the clock edge using nonblocking assignments.
	always_ff @(posedge clk) begin
		if (!rst_n) begin
			cycle_count <= 0;
			state <= STATE_IDLE;
			operand_a_shift <= 2'b00;
			operand_b_shift <= 2'b00;
			result_shift <= 3'b000;
			en_o <= 1'b0;
			out <= 1'b0;
		end
		else begin
			case (state)
				STATE_IDLE: begin
					if (en_i) begin
						operand_a_shift <= {operand_a_shift[0], ina};
						operand_b_shift <= {operand_b_shift[0], inb};
						cycle_count <= cycle_count + 1;
						state <= STATE_READ_SECOND;
					end
				end

				STATE_READ_SECOND: begin
					operand_a_shift <= {operand_a_shift[0], ina};
					operand_b_shift <= {operand_b_shift[0], inb};
					cycle_count <= cycle_count + 1;

					if (cycle_count + 1 == 2) begin
						result_shift <= {operand_a_shift[0], ina} + {operand_b_shift[0], inb};
						state <= STATE_OUTPUT;
					end
				end

				STATE_OUTPUT: begin
					out <= result_shift[2];
					result_shift <= {result_shift[1:0], 1'b0};
					cycle_count <= cycle_count + 1;

					if (cycle_count + 1 == 3)
						en_o <= 1'b1;
					if (cycle_count + 1 == 4)
						en_o <= 1'b0;

					if (cycle_count + 1 == 6) begin
						cycle_count <= 0;
						out <= 1'b0;
						state <= STATE_IDLE;
					end
				end
			endcase
		end
	end
endmodule
