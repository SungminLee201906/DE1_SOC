`uvm_analysis_imp_decl(_wr)
`uvm_analysis_imp_decl(_rd)

class fifo_scoreboard extends uvm_scoreboard;

`uvm_component_utils(fifo_scoreboard)

uvm_analysis_imp_wr #(wr_item, fifo_scoreboard) wr_imp;
uvm_analysis_imp_rd #(rd_item, fifo_scoreboard) rd_imp;

bit [7:0]   exp_q[$];
int unsigned n_match;
int unsigned n_mismatch;

function new(string name, uvm_component parent);
    super.new(name,parent);
    wr_imp = new("wr_imp", this);
    rd_imp = new("rd_imp", this);
endfunction


function void write_wr(wr_item t);
    if (!t.accepted) return;          // dropped write → nothing to remember
    exp_q.push_back(t.data);          // remember it, in order
endfunction

function void write_rd(rd_item t);
    bit [7:0] exp;
    if (!t.accepted) return;          // read on empty → nothing to check
    if (exp_q.size() == 0) begin      // DUT gave data but we expected nothing
        `uvm_error("SCB", "read with no expected data")
        return;
    end
    exp = exp_q.pop_front();          // oldest written byte
    if (t.data === exp) n_match++;
    else begin
        n_mismatch++;
        `uvm_error("SCB", $sformatf("exp=0x%02h got=0x%02h", exp, t.data))
    end
endfunction

function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    if (exp_q.size() != 0)
        `uvm_error("SCB", $sformatf("%0d bytes written but never read", exp_q.size()))
endfunction

function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("SCB", $sformatf("matches=%0d mismatches=%0d", n_match, n_mismatch), UVM_LOW)
endfunction


endclass