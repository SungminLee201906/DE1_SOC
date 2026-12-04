// 8 x 16-bit register file: 2 read ports (combinational), 1 write port (clocked)
module regs (
    input  logic        clk,
    input  logic        write_en,   // write enable
    input  logic [2:0]  waddr,      // register to write
    input  logic [15:0] wdata,      // value to write

    input  logic [2:0]  raddr_a,    // read port A (Rn)
    input  logic [2:0]  raddr_b,    // read port B (Rm, or Rd for STR)
    output logic [15:0] rdata_a,    // to A register
    output logic [15:0] rdata_b     // to B register
);

logic [15:0] R [0:7];   // R0 .. R7

// write: on the clock edge, only when write_en = 1
always_ff @(posedge clk)
    if (write_en) R[waddr] <= wdata;

// read: combinational, both ports at once
assign rdata_a = R[raddr_a];
assign rdata_b = R[raddr_b];

endmodule
