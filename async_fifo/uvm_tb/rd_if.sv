interface rd_if (input logic rd_clk);
  logic       rd_rst;     
  logic       rd_inc;     
  logic [7:0] rd_data;    
  logic       rd_empty;

clocking drv_cb @(posedge rd_clk);
    default input #1step output #1;
    output rd_inc;
    input rd_empty;
endclocking

clocking mon_cb @(posedge rd_clk);
    default input #1step;
    input rd_data, rd_rst, rd_inc, rd_empty;
endclocking

endinterface