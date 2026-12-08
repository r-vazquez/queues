//////////////////////////////////////////////////////////////////////////////////
// Company: ITESO
// Engineers: Roberto Vazquez
//
// Date: 21/11/2026
//
// Description:
// Testbench for the four issue queues, the integer, multiply and divide queues
// are three instances of the same module
//
//////////////////////////////////////////////////////////////////////////////////
`timescale 1ns/1ps

module queues_tb;

	localparam	TCLK = 10ns;

	logic			clk;
	logic			rst_n;

	//the dispatch unit broadcasts the same fields, only the enable differs
	logic	[31:0]	rs1_data;
	logic	[5:0]	rs1_tag;
	logic			rs1_val;
	logic	[31:0]	rs2_data;
	logic	[5:0]	rs2_tag;
	logic			rs2_val;
	logic	[5:0]	rd_tag;
	logic	[2:0]	opcode;
	logic	[15:0]	address;
	logic			ls_opcode;

	logic			en_int;
	logic			en_mul;
	logic			en_div;
	logic			en_ls;

	logic	[5:0]	cdb_tag;
	logic	[31:0]	cdb_data;
	logic			cdb_valid;

	logic			done_int;
	logic			done_mul;
	logic			done_div;
	logic			done_ls;

	logic			full_int,  rdy_int;
	logic	[31:0]	rsd_int,   rtd_int;
	logic	[5:0]	rdt_int;
	logic	[2:0]	opc_int;

	logic			full_mul,  rdy_mul;
	logic	[31:0]	rsd_mul,   rtd_mul;
	logic	[5:0]	rdt_mul;
	logic	[2:0]	opc_mul;

	logic			full_div,  rdy_div;
	logic	[31:0]	rsd_div,   rtd_div;
	logic	[5:0]	rdt_div;
	logic	[2:0]	opc_div;

	logic			full_ls,   rdy_ls;
	logic	[31:0]	addr_ls,   data_ls;
	logic	[5:0]	rdt_ls;
	logic			opc_ls;

	int				checks;
	int				errors;
	string			phase;

	//---------------------------------------------------------------- the queues
	issue_queue #(.DEPTH(4), .OPCODE_W(3)) u_integer (
		.clk(clk), .rst_n(rst_n),
		.dispatch_rs1_data(rs1_data), .dispatch_rs1_tag(rs1_tag), .dispatch_rs1_data_val(rs1_val),
		.dispatch_rs2_data(rs2_data), .dispatch_rs2_tag(rs2_tag), .dispatch_rs2_data_val(rs2_val),
		.dispatch_opcode(opcode), .dispatch_rd_tag(rd_tag), .dispatch_enable(en_int),
		.cdb_tag(cdb_tag), .cdb_data(cdb_data), .cdb_valid(cdb_valid),
		.issueblk_done(done_int),
		.issueque_full(full_int), .issueque_ready(rdy_int),
		.issueque_rs1_data(rsd_int), .issueque_rs2_data(rtd_int),
		.issueque_rd_tag(rdt_int), .issueque_opcode(opc_int)
	);

	//same module, the opcode field is tied off for multiply and divide
	issue_queue #(.DEPTH(4), .OPCODE_W(3)) u_multiply (
		.clk(clk), .rst_n(rst_n),
		.dispatch_rs1_data(rs1_data), .dispatch_rs1_tag(rs1_tag), .dispatch_rs1_data_val(rs1_val),
		.dispatch_rs2_data(rs2_data), .dispatch_rs2_tag(rs2_tag), .dispatch_rs2_data_val(rs2_val),
		.dispatch_opcode(3'b000), .dispatch_rd_tag(rd_tag), .dispatch_enable(en_mul),
		.cdb_tag(cdb_tag), .cdb_data(cdb_data), .cdb_valid(cdb_valid),
		.issueblk_done(done_mul),
		.issueque_full(full_mul), .issueque_ready(rdy_mul),
		.issueque_rs1_data(rsd_mul), .issueque_rs2_data(rtd_mul),
		.issueque_rd_tag(rdt_mul), .issueque_opcode(opc_mul)
	);

	issue_queue #(.DEPTH(4), .OPCODE_W(3)) u_divide (
		.clk(clk), .rst_n(rst_n),
		.dispatch_rs1_data(rs1_data), .dispatch_rs1_tag(rs1_tag), .dispatch_rs1_data_val(rs1_val),
		.dispatch_rs2_data(rs2_data), .dispatch_rs2_tag(rs2_tag), .dispatch_rs2_data_val(rs2_val),
		.dispatch_opcode(3'b000), .dispatch_rd_tag(rd_tag), .dispatch_enable(en_div),
		.cdb_tag(cdb_tag), .cdb_data(cdb_data), .cdb_valid(cdb_valid),
		.issueblk_done(done_div),
		.issueque_full(full_div), .issueque_ready(rdy_div),
		.issueque_rs1_data(rsd_div), .issueque_rs2_data(rtd_div),
		.issueque_rd_tag(rdt_div), .issueque_opcode(opc_div)
	);

	ld_st_queue #(.DEPTH(4)) u_ld_st (
		.clk(clk), .rst_n(rst_n),
		.dispatch_rs1_data(rs1_data), .dispatch_rs1_tag(rs1_tag), .dispatch_rs1_data_val(rs1_val),
		.dispatch_rs2_data(rs2_data), .dispatch_rs2_tag(rs2_tag), .dispatch_rs2_data_val(rs2_val),
		.dispatch_address(address), .dispatch_opcode(ls_opcode),
		.dispatch_rd_tag(rd_tag), .dispatch_enable(en_ls),
		.cdb_tag(cdb_tag), .cdb_data(cdb_data), .cdb_valid(cdb_valid),
		.issueblk_done(done_ls),
		.issueque_full(full_ls), .issueque_ready(rdy_ls),
		.issueque_address(addr_ls), .issueque_data(data_ls),
		.issueque_rd_tag(rdt_ls), .issueque_opcode(opc_ls)
	);

	initial clk = 1'b0;
	always #(TCLK/2) clk = ~clk;

	task automatic chk(input logic cond, input string what);
		checks++;
		if (!cond) begin
			errors++;
			$display("  FAIL  %-22s %s", phase, what);
		end
	endtask

	task automatic idle();
		en_int = 1'b0; en_mul = 1'b0; en_div = 1'b0; en_ls = 1'b0;
		cdb_valid = 1'b0;
		done_int = 1'b0; done_mul = 1'b0; done_div = 1'b0; done_ls = 1'b0;
	endtask

	task automatic reset_dut();
		idle();
		rs1_data = 32'd0; rs1_tag = 6'd0; rs1_val = 1'b1;
		rs2_data = 32'd0; rs2_tag = 6'd0; rs2_val = 1'b1;
		rd_tag = 6'd0; opcode = 3'd0; address = 16'd0; ls_opcode = 1'b0;
		rst_n = 1'b0;
		repeat (3) @(negedge clk);
		rst_n = 1'b1;
		@(negedge clk);
	endtask

	//writes one instruction into the integer queue
	task automatic push_int(input logic [5:0] rdt, input logic [2:0] op,
							input logic [31:0] sd, input logic [5:0] st, input logic sv,
							input logic [31:0] td, input logic [5:0] tt, input logic tv);
		rd_tag = rdt; opcode = op;
		rs1_data = sd; rs1_tag = st; rs1_val = sv;
		rs2_data = td; rs2_tag = tt; rs2_val = tv;
		en_int = 1'b1;
		@(negedge clk);
		en_int = 1'b0;
	endtask

	task automatic push_ls(input logic [5:0] rdt, input logic ld, input logic [15:0] off,
						   input logic [31:0] sd, input logic [5:0] st, input logic sv,
						   input logic [31:0] td, input logic [5:0] tt, input logic tv);
		rd_tag = rdt; ls_opcode = ld; address = off;
		rs1_data = sd; rs1_tag = st; rs1_val = sv;
		rs2_data = td; rs2_tag = tt; rs2_val = tv;
		en_ls = 1'b1;
		@(negedge clk);
		en_ls = 1'b0;
	endtask

	task automatic publish(input logic [5:0] t, input logic [31:0] d);
		cdb_tag = t; cdb_data = d; cdb_valid = 1'b1;
		@(negedge clk);
		cdb_valid = 1'b0;
	endtask

	//------------------------------------------------------------------ scenarios
	initial begin
		checks = 0;
		errors = 0;

		$display("\n=== 1. Reset leaves every queue empty ===  [t=%0d ns]", $time);
		phase = "reset";
		reset_dut();
		chk(!full_int && !rdy_int, "integer queue not empty after reset");
		chk(!full_ls  && !rdy_ls,  "ld_st queue not empty after reset");
		chk(!full_mul && !full_div, "mul or div not empty after reset");
		$display("  pass  all four queues empty");

		$display("\n=== 2. An instruction with both operands is ready one clock later ===  [t=%0d ns]", $time);
		phase = "no bypass";
		push_int(6'd10, 3'd1, 32'hAAAA_0001, 6'd0, 1'b1, 32'hBBBB_0001, 6'd0, 1'b1);
		chk(rdy_int === 1'b1, "entry did not become ready");
		chk(rdt_int === 6'd10, "wrong rd tag presented");
		chk(rsd_int === 32'hAAAA_0001, "wrong rs1 data presented");
		chk(opc_int === 3'd1, "wrong opcode presented");
		$display("  pass  stored first, candidate on the next clock");

		$display("\n=== 3. Issue block consumes it ===  [t=%0d ns]", $time);
		phase = "issue";
		done_int = 1'b1;
		@(negedge clk);
		done_int = 1'b0;
		chk(rdy_int === 1'b0, "queue still ready after the only entry left");
		$display("  pass  entry removed on done");

		$display("\n=== 4. A pending operand waits for the CDB ===  [t=%0d ns]", $time);
		phase = "waiting operand";
		push_int(6'd11, 3'd0, 32'd0, 6'd33, 1'b0, 32'hBBBB_0002, 6'd0, 1'b1);
		chk(rdy_int === 1'b0, "ready with an unknown operand");
		publish(6'd33, 32'hCAFE_0033);
		chk(rdy_int === 1'b1, "did not become ready after the CDB published");
		chk(rsd_int === 32'hCAFE_0033, "did not capture the published data");
		$display("  pass  operand captured from the CDB");
		done_int = 1'b1; @(negedge clk); done_int = 1'b0;

		$display("\n=== 5. Out of order issue, a younger ready instruction goes first ===  [t=%0d ns]", $time);
		phase = "out of order";
		push_int(6'd20, 3'd0, 32'd0, 6'd40, 1'b0, 32'd1, 6'd0, 1'b1);
		push_int(6'd21, 3'd2, 32'h1111_1111, 6'd0, 1'b1, 32'h2222_2222, 6'd0, 1'b1);
		chk(rdy_int === 1'b1, "no candidate although entry 1 is ready");
		chk(rdt_int === 6'd21, "oldest ready entry was not selected");
		done_int = 1'b1; @(negedge clk); done_int = 1'b0;
		chk(rdy_int === 1'b0, "entry 0 should still be waiting");
		$display("  pass  younger ready instruction issued ahead of a waiting one");

		$display("\n=== 6. The queue compacts after a middle entry leaves ===  [t=%0d ns]", $time);
		phase = "compaction";
		push_int(6'd22, 3'd0, 32'hDDDD_0001, 6'd0, 1'b1, 32'd0, 6'd0, 1'b1);
		publish(6'd40, 32'hFEED_0040);
		chk(rdy_int === 1'b1, "entry 0 did not become ready");
		chk(rdt_int === 6'd20, "oldest ready entry was not selected after compaction");
		done_int = 1'b1; @(negedge clk); done_int = 1'b0;
		chk(rdt_int === 6'd22, "remaining entry did not move down");
		done_int = 1'b1; @(negedge clk); done_int = 1'b0;
		chk(rdy_int === 1'b0, "queue should be empty");
		$display("  pass  entries shifted down correctly");

		$display("\n=== 7. Full flag and back pressure ===  [t=%0d ns]", $time);
		phase = "full";
		push_int(6'd1, 3'd0, 32'd1, 6'd0, 1'b1, 32'd1, 6'd0, 1'b1);
		push_int(6'd2, 3'd0, 32'd2, 6'd0, 1'b1, 32'd2, 6'd0, 1'b1);
		push_int(6'd3, 3'd0, 32'd3, 6'd0, 1'b1, 32'd3, 6'd0, 1'b1);
		chk(full_int === 1'b0, "full raised too early");
		push_int(6'd4, 3'd0, 32'd4, 6'd0, 1'b1, 32'd4, 6'd0, 1'b1);
		chk(full_int === 1'b1, "full not raised with four entries");
		done_int = 1'b1;
		#1;
		chk(full_int === 1'b0, "full should drop when an entry is leaving");
		@(negedge clk);
		done_int = 1'b0;
		$display("  pass  full accounts for the entry leaving, no clock lost");
		repeat (3) begin done_int = 1'b1; @(negedge clk); done_int = 1'b0; end

		$display("\n=== 8. The same module serves multiply and divide ===  [t=%0d ns]", $time);
		phase = "parameter reuse";
		rd_tag = 6'd30; rs1_data = 32'h3333_0001; rs1_tag = 6'd0; rs1_val = 1'b1;
		rs2_data = 32'h4444_0001; rs2_tag = 6'd0; rs2_val = 1'b1;
		en_mul = 1'b1; en_div = 1'b1;
		@(negedge clk);
		en_mul = 1'b0; en_div = 1'b0;
		chk(rdy_mul === 1'b1 && rdy_div === 1'b1, "mul or div did not become ready");
		chk(rdt_mul === 6'd30 && rdt_div === 6'd30, "wrong rd tag in mul or div");
		chk(opc_mul === 3'b000 && opc_div === 3'b000, "opcode not tied off");
		done_mul = 1'b1; done_div = 1'b1; @(negedge clk); done_mul = 1'b0; done_div = 1'b0;
		$display("  pass  three instances of one module behave the same");

		$display("\n=== 9. Load store address calculation ===  [t=%0d ns]", $time);
		phase = "address";
		push_ls(6'd50, 1'b1, 16'h0010, 32'h0000_1000, 6'd0, 1'b1, 32'd0, 6'd0, 1'b1);
		chk(rdy_ls === 1'b1, "load with a known base is not ready");
		chk(addr_ls === 32'h0000_1010, "address is not base plus offset");
		done_ls = 1'b1; @(negedge clk); done_ls = 1'b0;
		push_ls(6'd51, 1'b1, 16'hFFF8, 32'h0000_2000, 6'd0, 1'b1, 32'd0, 6'd0, 1'b1);
		chk(addr_ls === 32'h0000_1FF8, "negative offset not sign extended");
		done_ls = 1'b1; @(negedge clk); done_ls = 1'b0;
		$display("  pass  address computed with a sign extended offset");

		$display("\n=== 10. A store needs both operands, a load only the base ===  [t=%0d ns]", $time);
		phase = "store operands";
		push_ls(6'd52, 1'b0, 16'h0004, 32'h0000_3000, 6'd0, 1'b1, 32'd0, 6'd44, 1'b0);
		chk(rdy_ls === 1'b0, "store ready without its data");
		publish(6'd44, 32'hDEAD_0044);
		chk(rdy_ls === 1'b1, "store not ready after its data arrived");
		chk(data_ls === 32'hDEAD_0044, "store data not captured");
		chk(opc_ls === 1'b0, "opcode should mark a store");
		done_ls = 1'b1; @(negedge clk); done_ls = 1'b0;
		$display("  pass  store waited for rs2, load would not have");

		$display("\n=== 11. Memory accesses stay in order ===  [t=%0d ns]", $time);
		phase = "fifo order";
		//an older store that cannot go yet, then a younger load that could
		push_ls(6'd60, 1'b0, 16'h0000, 32'h0000_4000, 6'd0, 1'b1, 32'd0, 6'd55, 1'b0);
		push_ls(6'd61, 1'b1, 16'h0000, 32'h0000_5000, 6'd0, 1'b1, 32'd0, 6'd0, 1'b1);
		chk(rdy_ls === 1'b0, "a load bypassed an older store");
		publish(6'd55, 32'hBEEF_0055);
		chk(rdy_ls === 1'b1, "store did not become ready");
		chk(rdt_ls === 6'd60, "the older store is not the one presented");
		done_ls = 1'b1; @(negedge clk); done_ls = 1'b0;
		chk(rdy_ls === 1'b1 && rdt_ls === 6'd61, "the load did not follow the store");
		done_ls = 1'b1; @(negedge clk); done_ls = 1'b0;
		$display("  pass  the queue behaved as a true FIFO");

		$display("\n=== 12. Write and issue on the same clock ===  [t=%0d ns]", $time);
		phase = "write and issue";
		push_int(6'd70, 3'd0, 32'd7, 6'd0, 1'b1, 32'd7, 6'd0, 1'b1);
		chk(rdy_int === 1'b1, "entry not ready");
		rd_tag = 6'd71; rs1_data = 32'd8; rs1_val = 1'b1; rs2_data = 32'd8; rs2_val = 1'b1;
		en_int = 1'b1; done_int = 1'b1;
		@(negedge clk);
		en_int = 1'b0; done_int = 1'b0;
		chk(rdy_int === 1'b1 && rdt_int === 6'd71, "the new instruction was lost");
		done_int = 1'b1; @(negedge clk); done_int = 1'b0;
		chk(rdy_int === 1'b0, "queue should be empty");
		$display("  pass  an entry left and another arrived on the same clock");

		$display("\n--------------------------------------------------");
		$display(" %0d checks, %0d failures", checks, errors);
		if (errors == 0)
			$display(" RESULT: ALL TESTS PASSED");
		else
			$display(" RESULT: %0d TEST(S) FAILED", errors);
		$display("--------------------------------------------------\n");

		$finish;
	end

	initial begin
		#(TCLK * 20000);
		$display("ERROR: testbench timeout");
		$finish;
	end

endmodule
