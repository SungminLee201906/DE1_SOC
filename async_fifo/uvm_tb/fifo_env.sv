class fifo_env extends uvm_env;
  `uvm_component_utils(fifo_env)

  wr_agent        wr_agt;
  rd_agent        rd_agt;
  fifo_scoreboard scb;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    wr_agt = wr_agent::type_id::create("wr_agt", this);
    rd_agt = rd_agent::type_id::create("rd_agt", this);
    scb    = fifo_scoreboard::type_id::create("scb", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    wr_agt.mon.ap.connect(scb.wr_imp);   
    rd_agt.mon.ap.connect(scb.rd_imp);   
  endfunction
endclass
