class fifo_base_test extends uvm_test;
`uvm_component_utils(fifo_base_test)

fifo_env env;

function new(string name, uvm_component parent);
    super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = fifo_env::type_id::create("env", this);
endfunction

  task run_phase(uvm_phase phase);
    wr_seq wseq = wr_seq::type_id::create("wseq");
    rd_seq rseq = rd_seq::type_id::create("rseq");
    rseq.num_items = 40;

    phase.raise_objection(this);
    fork
      wseq.start(env.wr_agt.sqr);      // writes and reads run at the same time
      rseq.start(env.rd_agt.sqr);
    join                               // wait until BOTH finish
    #100ns;                            // let the last data cross the clock domains
    phase.drop_objection(this);
  endtask
endclass
