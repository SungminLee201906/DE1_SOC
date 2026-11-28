`timescale 1ns/1ps
module alu_tb;

logic  [15:0]  	sim_ain;
logic  [15:0] 	sim_bin;
logic  [1:0] 	sim_alu_op;

logic [15:0] 	sim_out;
logic [2:0]		sim_status;

localparam logic [1:0] ADD = 2'b00 ;
localparam logic [1:0] SUB = 2'b01;
localparam logic [1:0] AND = 2'b10;
localparam logic [1:0] MVN = 2'b11;


 alu dut (
    .ain    (sim_ain),
    .bin    (sim_bin),
    .alu_op (sim_alu_op),
    .out    (sim_out),
    .status (sim_status)
  );

int errors =0;

task automatic check (
	input logic [15:0] a,
	input logic [15:0] b,
	input logic [1:0]  alu_op,
	input logic [15:0] out,        // expected result

	input logic z,
	input logic n,
	input logic v,

	input bit check_v =1
);

sim_ain = a;
sim_bin = b;
sim_alu_op = alu_op;

#5;

 if (sim_out !== out || sim_status[2] !== z || sim_status[1] !== n ||
        (check_v && sim_status[0] !==v)) begin
			errors++;
			$display("FAIL: a=%h b=%h op=%b -> out=%h ZNV=%b (expected out=%h ZNV=%b%b%b)",
			         a, b, alu_op, sim_out, sim_status, out, z, n, v);
		end
endtask


  initial begin
    //      a        b        op   out      Z  N  V
    check(16'd5,   16'd3,   ADD, 16'd8,   0, 0, 0);   // 5 + 3
    check(16'd3,   16'd3,   SUB, 16'd0,   1, 0, 0);   // 3 - 3 = 0 (Z)
    check(16'd3,   16'd5,   SUB, 16'hFFFE,0, 1, 0);   // 3 - 5 = -2 (N)
    check(16'h7FFF,16'd1,   ADD, 16'h8000,0, 1, 1);   // max + 1 overflows
    check(16'h8000,16'd1,   SUB, 16'h7FFF,0, 0, 1);   // min - 1 overflows
    check(16'hFFFF,16'hFFFF,ADD, 16'hFFFE,0, 1, 0);   // -1 + -1 = -2, no overflow
    check(16'h00FF,16'h0F0F,AND, 16'h000F,0, 0, 0, 0);// AND (V not checked)
    check(16'h1234,16'h00FF,MVN, 16'hFF00,0, 1, 0, 0);// MVN ignores a (V not checked)

    if (errors == 0) $display("PASS: alu");
    else             $display("FAIL: %0d check(s) failed", errors);
    $finish;
  end

endmodule
