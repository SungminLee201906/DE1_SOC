`timescale 1ns/1ps
module tb_top;
  import uvm_pkg::*;
  import fifo_pkg::*;

  //1. Clocks at different speeds for CDC
  logic wr_clk = 0;
  logic rd_clk = 0;

  always #5 wr_clk = ~wr_clk; //100MHz
  always #7 rd_clk = ~rd_clk; //~71MHz

  //2. Interfaces
  wr_if wr_vif(wr_clk);
  rd_if rd_vif(rd_clk);

  //3. DUT, wired to the interface signals
  async_FIFO dut (
    .wr_clk  (wr_clk),          .rd_clk  (rd_clk),
    .wr_rst  (wr_vif.wr_rst),   .rd_rst  (rd_vif.rd_rst),
    .wr_inc  (wr_vif.wr_inc),   .rd_inc  (rd_vif.rd_inc),
    .wr_data (wr_vif.wr_data),  .rd_data (rd_vif.rd_data),
    .wr_full (wr_vif.wr_full),  .rd_empty(rd_vif.rd_empty)
  );

  //4. Reset
 initial begin
    wr_vif.wr_rst = 1; 
    rd_vif.rd_rst = 1;
    #50;
    wr_vif.wr_rst = 0; 
    rd_vif.rd_rst = 0;
  end

  //5. Hand the vifs to UVM, then start the test
 initial begin
    uvm_config_db#(virtual wr_if)::set(null, "uvm_test_top.env.wr_agt.*", "vif", wr_vif);
    uvm_config_db#(virtual rd_if)::set(null, "uvm_test_top.env.rd_agt.*", "vif", rd_vif);
    run_test("fifo_base_test");
  end
endmodule