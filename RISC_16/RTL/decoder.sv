module decoder(

input logic  [15:0] instr,		 //instruction in

output logic [1:0] 	alu_op,     //To Alu
output logic [15:0] sximm5,     //constant 5 bits
output logic [15:0] sximm8,     //constant 8 bits
output logic [1:0] 	shift,      //To shifter
output logic [2:0] 	rf_raddr_a, //To reg_file read from register port A
output logic [2:0] 	rf_raddr_b, //To reg_file read from register port B
output logic [2:0] 	rf_waddr,   //To reg_file write to register
output logic [2:0] 	opcode,     //To Controller
output logic [1:0] 	op		    //To Controller
);

logic [2:0] rn;
logic [2:0] rd;
logic [2:0] rm;

// opcodes
localparam logic [2:0] OP_MOV = 3'b110;
localparam logic [2:0] OP_LDR = 3'b011;
localparam logic [2:0] OP_STR = 3'b100;

// instruction type and operation
assign opcode = instr[15:13];
assign op     = instr[12:11];
assign alu_op = instr[12:11];

// register fields
assign rn = instr[10:8];
assign rd = instr[7:5];
assign rm = instr[2:0];

// sign-extended immediates: copy the top bit into the new upper bits
assign sximm8 = {{8{instr[7]}},  instr[7:0]};
assign sximm5 = {{11{instr[4]}}, instr[4:0]};


logic is_mov_imm;
logic is_ldr;
logic is_str;

assign is_mov_imm = (opcode == OP_MOV) && (op == 2'b10);
assign is_ldr     = (opcode == OP_LDR);
assign is_str     = (opcode == OP_STR);

// shift
assign shift = (is_ldr || is_str) ? 2'b00 : instr[4:3];

// register-file addresses
assign rf_raddr_a = rn;                       // first operand / base address
assign rf_raddr_b = is_str     ? rd : rm;     // STR reads the value to store (Rd)
assign rf_waddr   = is_mov_imm ? rn : rd;     // MOV #im8 writes Rn, all others write Rd


endmodule







