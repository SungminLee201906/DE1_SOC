package fifo_pkg;
  import uvm_pkg::*;          
  `include "uvm_macros.svh"   

  `include "wr_item.sv"
  `include "rd_item.sv"
  `include "wr_driver.sv"
  `include "rd_driver.sv"
  `include "wr_monitor.sv"
  `include "rd_monitor.sv"
  `include "wr_agent.sv"
  `include "rd_agent.sv"
  `include "wr_seq.sv"
  `include "rd_seq.sv"
  `include "fifo_scoreboard.sv"
  `include "fifo_env.sv"
  `include "fifo_base_test.sv"
endpackage
