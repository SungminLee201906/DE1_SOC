// RISC-16 controller: Moore FSM, outputs depend only on the current state
module controller (
    input  logic       clk,
    input  logic       reset,        // async, active high
    input  logic [2:0] opcode,       // from decoder
    input  logic [1:0] op,           // from decoder

    // datapath
    output logic       loada,
    output logic       loadb,
    output logic       asel,
    output logic       bsel,
    output logic       loadc,
    output logic       loads,
    output logic [1:0] vsel,
    output logic       rf_write_en,

    // fetch / memory
    output logic       load_pc,
    output logic       reset_pc,
    output logic       addr_sel,     // 1 = PC, 0 = data_addr
    output logic       load_ir,
    output logic       load_addr,
    output logic [1:0] mem_cmd
);

// opcodes
localparam logic [2:0] OP_ALU  = 3'b101;
localparam logic [2:0] OP_MOV  = 3'b110;
localparam logic [2:0] OP_LDR  = 3'b011;
localparam logic [2:0] OP_STR  = 3'b100;
localparam logic [2:0] OP_HALT = 3'b111;

// memory commands (same encoding as before)
localparam logic [1:0] MREAD  = 2'b00;
localparam logic [1:0] MWRITE = 2'b01;
localparam logic [1:0] MNONE  = 2'b10;

// states
typedef enum logic [3:0] {
    RESET,
    FETCH_READ,
    FETCH_LOAD_IR,
    INCREMENT_PC,
    WRITE_IMMEDIATE,
    READ_OPERANDS,
    EXECUTE,
    WRITE_REGISTER,
    COMPUTE_ADDRESS,
    SAVE_ADDRESS,
    LOAD_READ,
    LOAD_WRITEBACK,
    STORE_DATA,
    STORE_WRITE,
    HALT
} state_t;

state_t state, next_state;

always_ff @(posedge clk or posedge reset) begin
	if (reset) 
		state <= RESET;
	else
		state <= next_state;
end


always_comb begin
    // defaults: everything off, stay in the same state
    next_state  = state;
    loada       = 0;
    loadb       = 0;
    asel        = 0;
    bsel        = 0;
    loadc       = 0;
    loads       = 0;
    vsel        = 2'b00;
    rf_write_en = 0;
    load_pc     = 0;
    reset_pc    = 0;
    addr_sel    = 0;
    load_ir     = 0;
    load_addr   = 0;
    mem_cmd     = MNONE;

case (state) 
		RESET: begin
			reset_pc = 1;
			load_pc  = 1;
			next_state = FETCH_READ;
		end

		FETCH_READ : begin
			addr_sel = 1;
            mem_cmd  = MREAD;
			next_state = FETCH_LOAD_IR;
		end

    	FETCH_LOAD_IR : begin
            addr_sel = 1;
            mem_cmd  = MREAD;
            load_ir  = 1;
            next_state = INCREMENT_PC;
        end

    	INCREMENT_PC : begin
            load_pc = 1;
            if (opcode == OP_HALT)
                next_state = HALT;
            else if ((opcode == OP_MOV) && (op == 2'b10))
                next_state = WRITE_IMMEDIATE;
            else
                next_state = READ_OPERANDS;
        end
            
    	WRITE_IMMEDIATE : begin
            vsel        = 2'b01;     // wdata = sximm8
            rf_write_en = 1'b1;
            next_state = FETCH_READ;
        end

        READ_OPERANDS : begin
            loada = 1;
            loadb = 1;
            if ((opcode == OP_LDR) || (opcode == OP_STR))
                next_state = COMPUTE_ADDRESS;
            else
                next_state = EXECUTE;
        end

        EXECUTE : begin
            if ((opcode == OP_ALU) && (op == 2'b01)) begin   
                loads      = 1;
                next_state = FETCH_READ;
            end else begin
                loadc      = 1;
                asel       = (opcode == OP_MOV);              
                next_state = WRITE_REGISTER;
            end
        end

        WRITE_REGISTER : begin
            vsel        = 2'b00;     
            rf_write_en = 1;
            next_state  = FETCH_READ;
        end

    	COMPUTE_ADDRESS : begin
            bsel  = 1;
            loadc = 1;
            next_state = SAVE_ADDRESS;
        end

    	SAVE_ADDRESS : begin
            load_addr = 1;
            next_state = (opcode == OP_LDR) ? LOAD_READ : STORE_DATA;
        end

        LOAD_READ : begin
            mem_cmd    = MREAD;       
            next_state = LOAD_WRITEBACK;
        end

        LOAD_WRITEBACK : begin
            mem_cmd     = MREAD;      
            vsel        = 2'b11;      
            rf_write_en = 1;
            next_state  = FETCH_READ;
        end

        STORE_DATA : begin
            asel       = 1;           
            loadc      = 1;
            next_state = STORE_WRITE;
        end

        STORE_WRITE : begin
            mem_cmd    = MWRITE;      
            next_state = FETCH_READ;
        end

        HALT : begin
            next_state = HALT;        
        end

        default : next_state = RESET;

    endcase

end


endmodule