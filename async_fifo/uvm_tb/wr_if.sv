interface wr_if (input logic wr_clk);

  logic       wr_rst;     
  logic       wr_inc;     
  logic [7:0] wr_data;    
  logic       wr_full;

  //Clocking block for the driver
  clocking drv_cb @ (posedge wr_clk);
    default input #1step output #1;
    output wr_inc, wr_data;
    input wr_full;
  endclocking    

  //clocking block for the monitor
  clocking mon_cb @(posedge wr_clk);
    default input #1step;
    input wr_rst, wr_inc, wr_data, wr_full;
  endclocking
  
  endinterface