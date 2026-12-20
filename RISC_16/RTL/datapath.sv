module datapath (
    input  logic        clk,

    // from decoder
    input  logic [2:0]  rf_raddr_a,   // Rn  -> read port A
    input  logic [2:0]  rf_raddr_b,   // Rm (or Rd for STR) -> read port B
    input  logic [2:0]  rf_waddr,     // register to write
    input  logic [1:0]  shift,        // shifter op for B
    input  logic [1:0]  alu_op,       // ALU op
    input  logic [15:0] sximm5,       // sign-extended imm5 (LDR/STR offset)
    input  logic [15:0] sximm8,       // sign-extended imm8 (MOV #im8)

    // from controller
    input  logic        rf_write_en,  // write regs
    input  logic [1:0]  vsel,         // writeback mux: 00 C, 01 sximm8, 10 pc, 11 mdata
    input  logic        loada,        // A <= rdata_a
    input  logic        loadb,        // B <= rdata_b
    input  logic        asel,         // ain = 0 when 1
    input  logic        bsel,         // bin = sximm5 when 1
    input  logic        loadc,        // C <= ALU out
    input  logic        loads,        // {Z,N,V} <= status

    // from cpu / memory
    input  logic [15:0] m_data,        // data read from RAM (LDR)
    input  logic [7:0]  pc,           // program counter

    // outputs
    output logic [15:0] datapath_out, // register C
    output logic        Z,            // zero
    output logic        N,            // negative
    output logic        V             // overflow
);


// writeback mux -> regs
logic [15:0] wdata;

// regs read ports -> A / B flops
logic [15:0] rdata_a;
logic [15:0] rdata_b;

// A / B flop outputs
logic [15:0] rdata_a_q;
logic [15:0] rdata_b_q;

// shifter output (B shifted)
logic [15:0] s_out;

// asel / bsel mux outputs -> alu
logic [15:0] ain;
logic [15:0] bin;

// alu outputs, C flop output
logic [15:0] alu_out;
logic [15:0] alu_out_q;
logic [2:0]  alu_status;   // {Z, N, V}

// ---------------------------------------------------------------------------
// Writeback mux (vsel): what gets written into regs
// ---------------------------------------------------------------------------
always_comb begin
	case(vsel)
	     2'b00: wdata = alu_out_q;               
         2'b01: wdata = sximm8;          
         2'b10: wdata = {8'b0, pc};      
         2'b11: wdata = m_data;
	endcase
end

// ---------------------------------------------------------------------------
// Register file R0-R7: 2 read ports, 1 write port
// ---------------------------------------------------------------------------
regs u_regs (
    .clk      (clk		  ),
    .write_en (rf_write_en),
    .waddr    (rf_waddr   ),
    .wdata    (wdata      ),
    .raddr_a  (rf_raddr_a ),
    .raddr_b  (rf_raddr_b ),
    .rdata_a  (rdata_a    ),
    .rdata_b  (rdata_b    )
);

// ---------------------------------------------------------------------------
// A / B operand flops (loada, loadb)
// ---------------------------------------------------------------------------
always_ff @ (posedge clk) begin
	if (loada)
		rdata_a_q <= rdata_a;
	if (loadb)
		rdata_b_q <= rdata_b;
end

// ---------------------------------------------------------------------------
// Shifter: shifts B only
// ---------------------------------------------------------------------------
shifter u_shifter (
    .s_in	   (rdata_b_q),
    .shift	   (shift),
    .s_out     (s_out)
);

// ---------------------------------------------------------------------------
// ALU input muxes: asel (A or 0), bsel (shifted B or sximm5)
// ---------------------------------------------------------------------------
assign ain = (asel)? 16'b0  : rdata_a_q;
assign bin = (bsel)? sximm5 : s_out;

// ---------------------------------------------------------------------------
// ALU
// ---------------------------------------------------------------------------
 alu u_alu (
	.ain	  (ain		 ),
	.bin	  (bin		 ),
	.alu_op   (alu_op	 ),
	.out      (alu_out	 ),
    .status   (alu_status)
);

// ---------------------------------------------------------------------------
// C result flop (loadc) and status flags (loads)
// ---------------------------------------------------------------------------
always_ff @(posedge clk) begin
    if (loadc)
		alu_out_q <= alu_out;
    if (loads) 
		{Z, N, V} <= alu_status;
end

// ---------------------------------------------------------------------------
// Output: C goes to memory (address / store data) and data_addr
// ---------------------------------------------------------------------------
assign datapath_out = alu_out_q;

endmodule
