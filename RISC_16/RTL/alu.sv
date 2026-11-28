module alu(
	input logic  [15:0]  	ain,
	input logic  [15:0] 	bin,
	input logic  [1:0] 		alu_op,

	output logic [15:0] 	out,
	output logic [2:0]		status
);

logic [15:0] 	sum; 
logic 			subtract;
logic 			overflow;


//---------------------------------status register----------------------------- 
//status[2] : zero output
//status[1] : negative output out[15] = 1
//status[0] : overflow
//-----------------------------------------------------------------------------

assign status = {(out == 16'b0), out[15], overflow};   // {Z, N, V}

always_comb begin
	case(alu_op) 	
		2'b00: out = sum;
		2'b01: out = sum;
		2'b10: out = ain & bin;
		default: out = ~bin;
	endcase
end


assign {overflow, sum} = add_sub(ain, bin, subtract);
assign subtract = (alu_op == 2'b01) ? 1'b1 : 1'b0;



// Add or subtract with signed-overflow detect
// returns {ovf, s}:  sub = 0 → a + b,  sub = 1 → a - b
  function automatic logic [16:0] add_sub (
    input logic [15:0] a,
    input logic [15:0] b,
    input logic        sub
  );
    logic [15:0] b_in;
    logic [14:0] s_low;
    logic        s_sign, c1, c2;

    b_in         = b ^ {16{sub}};                // invert b when subtracting
    {c1, s_low}  = a[14:0] + b_in[14:0] + sub;   // lower 15 bits; c1 = carry into the sign bit
    {c2, s_sign} = a[15] + b_in[15] + c1;        // sign bit; c2 = carry out
    return {c1 ^ c2, s_sign, s_low};             // {ovf, s[15:0]}
  endfunction


endmodule