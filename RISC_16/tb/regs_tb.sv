`timescale 1ns/1ps
module regs_tb;

logic 	     sim_clk = 0;
logic		 sim_write_en;
logic [2:0]  sim_waddr;
logic [15:0] sim_wdata;
logic [2:0]  sim_raddr_a;
logic [2:0]  sim_raddr_b;
logic [15:0] sim_rdata_a;
logic [15:0] sim_rdata_b;

regs dut (
    .clk      (sim_clk),
    .write_en (sim_write_en),
    .waddr    (sim_waddr),
    .wdata    (sim_wdata),
    .raddr_a  (sim_raddr_a),
    .raddr_b  (sim_raddr_b),
    .rdata_a  (sim_rdata_a),
    .rdata_b  (sim_rdata_b)
);

always #5 sim_clk = ~sim_clk;

int error = 0;

task automatic write_reg (
    input logic [2:0]  addr,     // which register
    input logic [15:0] data      // value to store
);
   @(negedge sim_clk);
   sim_write_en = 1; 
   sim_waddr = addr;
   sim_wdata = data;
   @(negedge sim_clk);
   sim_write_en = 0;

endtask

task automatic check_reg (
    input logic [2:0]  addr_a,   // register to read on port A
    input logic [2:0]  addr_b,   // register to read on port B
    input logic [15:0] exp_a,    // expected rdata_a
    input logic [15:0] exp_b     // expected rdata_b
);
	@(negedge sim_clk);
	sim_raddr_a = addr_a;
	sim_raddr_b = addr_b;
	@(negedge sim_clk);
		if((exp_a !== sim_rdata_a) || (exp_b !== sim_rdata_b)) begin

			error++;
			$display("FAIL: a[%0d]=%h (exp %h)  b[%0d]=%h (exp %h)",
            addr_a, sim_rdata_a, exp_a, addr_b, sim_rdata_b, exp_b);
		end
endtask

initial begin
	sim_write_en = 0;
    sim_raddr_a  = 0;
    sim_raddr_b  = 0;

	 // 1. write every register with a distinct value
    for (int i = 0; i < 8; i++)
        write_reg(i, 16'hA000 + i);

	// 2. read them back, two at a time (A and B different)
    for (int i = 0; i < 8; i++)
        check_reg(i, 7 - i, 16'hA000 + i, 16'hA000 + (7 - i));

	// 3. both ports on the same register
    check_reg(3, 3, 16'hA003, 16'hA003);
	  
	// 4. overwrite one register, others unchanged
    write_reg(5, 16'h1234);
    check_reg(5, 4, 16'h1234, 16'hA004);

	// 5. write_en = 0 must NOT write
    @(negedge sim_clk);
    sim_write_en = 0;
    sim_waddr    = 2;
    sim_wdata    = 16'hDEAD;
    @(negedge sim_clk);                   // posedge passes, no write
    check_reg(2, 2, 16'hA002, 16'hA002);

	if (error == 0) $display("PASS: regs");
    else            $display("FAIL: %0d check(s) failed", error);
    $finish;
end

endmodule




