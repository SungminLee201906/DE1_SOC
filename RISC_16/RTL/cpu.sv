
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





