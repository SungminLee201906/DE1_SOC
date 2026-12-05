// Shifts the B operand by one bit, selected by the instruction's sh field
module shifter (
    input  logic [15:0] s_in,    // value to shift (B)
    input  logic [1:0]  shift,   // 00 none, 01 <<1, 10 >>1 logical, 11 >>1 arithmetic
    output logic [15:0] s_out    // shifted value
);

always_comb begin
    case (shift)
        2'b00: s_out = s_in;                      // no shift
        2'b01: s_out = s_in << 1;                 // left 1, fill 0
        2'b10: s_out = s_in >> 1;                 // right 1, fill 0 (logical)
        2'b11: s_out = {s_in[15], s_in[15:1]};    // right 1, keep sign (arithmetic)
    endcase
end

endmodule
