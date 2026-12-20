// RISC-16 CPU: IR, PC, decoder, controller, datapath. RAM and I/O live outside.
module cpu (
    input  logic        clk,
    input  logic        reset,         // async, active high

    // memory interface
    output logic [8:0]  mem_addr,      // 0-255 RAM, 256-511 I/O
    output logic [1:0]  mem_cmd,       // MREAD / MWRITE / MNONE
    output logic [15:0] write_data,    // data to RAM (C)
    input  logic [15:0] read_data,     // data from RAM / I/O
    output logic        mwrite,        // RAM write enable (MWRITE & RAM range)
    output logic        enable,        // RAM read gate (MREAD & RAM range)

    // status
    output logic [15:0] datapath_out,
    output logic        Z,
    output logic        N,
    output logic        V
);

localparam logic [1:0] MREAD  = 2'b00;
localparam logic [1:0] MWRITE = 2'b01;

// IR
logic [15:0] read_data_q;

// Decoder outputs
logic [1:0]  alu_op;
logic [15:0] sximm5;
logic [15:0] sximm8;
logic [1:0]  shift;
logic [2:0]  rf_raddr_a;
logic [2:0]  rf_raddr_b;
logic [2:0]  rf_waddr;
logic [2:0]  opcode;
logic [1:0]  op;

// Controller outputs
logic        loada;
logic        loadb;
logic        asel;
logic        bsel;
logic        loadc;
logic        loads;
logic [1:0]  vsel;
logic        rf_write_en;
logic        load_pc;
logic        reset_pc;
logic        addr_sel;
logic        load_ir;
logic        load_addr;

// PC
logic [7:0]  pc;
logic [7:0]  pc_q;

// Data address
logic [8:0]  data_addr;
logic [8:0]  data_addr_q;

// IR
always_ff @(posedge clk) begin
    if (load_ir)
        read_data_q <= read_data;
end

// Decoder
decoder u_decoder (
    .instr      (read_data_q),
    .alu_op     (alu_op),
    .sximm5     (sximm5),
    .sximm8     (sximm8),
    .shift      (shift),
    .rf_raddr_a (rf_raddr_a),
    .rf_raddr_b (rf_raddr_b),
    .rf_waddr   (rf_waddr),
    .opcode     (opcode),
    .op         (op)
);

// Controller
controller u_controller (
    .clk         (clk),
    .reset       (reset),
    .opcode      (opcode),
    .op          (op),
    .loada       (loada),
    .loadb       (loadb),
    .asel        (asel),
    .bsel        (bsel),
    .loadc       (loadc),
    .loads       (loads),
    .vsel        (vsel),
    .rf_write_en (rf_write_en),
    .load_pc     (load_pc),
    .reset_pc    (reset_pc),
    .addr_sel    (addr_sel),
    .load_ir     (load_ir),
    .load_addr   (load_addr),
    .mem_cmd     (mem_cmd)
);

// Datapath
datapath u_datapath (
    .clk          (clk),
    .rf_raddr_a   (rf_raddr_a),
    .rf_raddr_b   (rf_raddr_b),
    .rf_waddr     (rf_waddr),
    .shift        (shift),
    .alu_op       (alu_op),
    .sximm5       (sximm5),
    .sximm8       (sximm8),
    .rf_write_en  (rf_write_en),
    .vsel         (vsel),
    .loada        (loada),
    .loadb        (loadb),
    .asel         (asel),
    .bsel         (bsel),
    .loadc        (loadc),
    .loads        (loads),
    .m_data       (read_data),
    .pc           (pc_q),
    .datapath_out (datapath_out),
    .Z            (Z),
    .N            (N),
    .V            (V)
);

// Program counter
assign pc = reset_pc ? 8'd0 : pc_q + 8'd1;

always_ff @(posedge clk) begin
    if (load_pc)
        pc_q <= pc;
end

// Data address
assign data_addr = datapath_out[8:0];

always_ff @(posedge clk) begin
    if (load_addr)
        data_addr_q <= data_addr;
end

// Memory address mux
assign mem_addr = addr_sel ? {1'b0, pc_q} : data_addr_q;

// Memory data and decode (bit 8 = 0 is RAM)
assign write_data = datapath_out;
assign enable     = (mem_cmd == MREAD)  && !mem_addr[8];
assign mwrite     = (mem_cmd == MWRITE) && !mem_addr[8];

endmodule
