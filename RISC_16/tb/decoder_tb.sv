`timescale 1ns/1ps
module decoder_tb;

logic [15:0]  sim_instr;        // instruction in

logic [1:0]   sim_alu_op;       // to ALU
logic [15:0]  sim_sximm5;       // sign-extended imm5
logic [15:0]  sim_sximm8;       // sign-extended imm8
logic [1:0]   sim_shift;        // to shifter
logic [2:0]   sim_rf_raddr_a;   // reg file read port A
logic [2:0]   sim_rf_raddr_b;   // reg file read port B
logic [2:0]   sim_rf_waddr;     // reg file write address
logic [2:0]   sim_opcode;       // to controller
logic [1:0]   sim_op;           // to controller

decoder dut (
    .instr      (sim_instr),
    .alu_op     (sim_alu_op),
    .sximm5     (sim_sximm5),
    .sximm8     (sim_sximm8),
    .shift      (sim_shift),
    .rf_raddr_a (sim_rf_raddr_a),
    .rf_raddr_b (sim_rf_raddr_b),
    .rf_waddr   (sim_rf_waddr),
    .opcode     (sim_opcode),
    .op         (sim_op)
);

int errors = 0;

// Drive one instruction, wait, compare outputs to hand-decoded values.
// Pass 'x for any expected field that doesn't matter for that instruction:
// ==? treats x bits in the expected value as "don't care".
task automatic check (
    input string       name,
    input logic [15:0] instr,
    input logic [2:0]  raddr_a,
    input logic [2:0]  raddr_b,
    input logic [2:0]  waddr,
    input logic [1:0]  shift,
    input logic [15:0] sximm5,
    input logic [15:0] sximm8
);
    sim_instr = instr;
    #5;

    if (!(sim_rf_raddr_a ==? raddr_a) || !(sim_rf_raddr_b ==? raddr_b) ||
        !(sim_rf_waddr   ==? waddr)   || !(sim_shift      ==? shift)   ||
        !(sim_sximm5     ==? sximm5)  || !(sim_sximm8     ==? sximm8)) begin
        errors++;
        $display("FAIL %s: instr=%b -> a=%0d b=%0d w=%0d sh=%b imm5=%h imm8=%h",
                 name, instr, sim_rf_raddr_a, sim_rf_raddr_b, sim_rf_waddr,
                 sim_shift, sim_sximm5, sim_sximm8);
        $display("     expected:            a=%0d b=%0d w=%0d sh=%b imm5=%h imm8=%h",
                 raddr_a, raddr_b, waddr, shift, sximm5, sximm8);
    end
endtask

initial begin
    //     name             instr (opcode_op_Rn_Rd_sh_Rm / im8 / im5)   a     b     w     sh     imm5      imm8
    check("ADD R2,R0,R1",    16'b101_00_000_010_00_001,                  3'd0, 3'd1, 3'd2, 2'b00, 'x,       'x);
    check("ADD ..,LSL#1",    16'b101_00_000_010_01_001,                  3'd0, 3'd1, 3'd2, 2'b01, 'x,       'x);
    check("MOV R4,#-3",      16'b110_10_100_11111101,                    'x,   'x,   3'd4, 'x,    'x,       16'hFFFD);
    check("LDR R2,[R1,#-2]", 16'b011_00_001_010_11110,                   3'd1, 'x,   3'd2, 2'b00, 16'hFFFE, 'x);
    check("STR R2,[R1,#1]",  16'b100_00_001_010_00001,                   3'd1, 3'd2, 'x,   2'b00, 16'h0001, 'x);

    if (errors == 0) $display("PASS: decoder");
    else             $display("FAIL: %0d check(s) failed", errors);
    $finish;
end

endmodule
