class packet;
	rand bit [1:0] kind;
	rand bit [7:0] length;
	rand bit [31:0] Addr;

	constraint legal_kind_c {
		kind inside {2'd0, 2'd1, 2'd3};
	}

	constraint length_range_c {
		length inside {[1:16]};
	}

	constraint control_packet_length_c {
		(kind == 2'd3) -> (length >= 8);
	}

	constraint aligned_address_c {
		Addr >= 32'h0000_ffff;
		Addr <= 32'hffff_0000;
		Addr[1:0] == 2'b00;
	}

	constraint address_distribution_c {
		Addr dist {
			32'h0001_0000 := 50,
			32'h0001_0004 := 20,
			32'h0002_0000 := 30
		};
	}
endclass

module randomization_examples;
	packet pkt;

	initial begin
		pkt = new();

		repeat (5) begin
			if (pkt.randomize() with { length <= 12; } == 0)
				$fatal(1, "Packet randomization failed");

			$display("kind=%0d length=%0d Addr=0x%08h",
				pkt.kind, pkt.length, pkt.Addr);
		end

		$finish;
	end
endmodule
