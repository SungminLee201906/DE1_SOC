class rd_monitor extends uvm_monitor;

`uvm_component_utils(rd_monitor)

virtual rd_if vif;
uvm_analysis_port #(rd_item) ap;

function new (string name, uvm_component parent);
    super.new(name,parent);
    ap = new("ap", this);
endfunction

function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual rd_if)::get(this, "", "vif", vif))
        `uvm_fatal("NOVIF", "rd_monitor: virtual rd_if not set")
endfunction

task run_phase (uvm_phase phase);
    rd_item item;
    forever begin
        @(vif.mon_cb);
        if (vif.mon_cb.rd_rst === 1'b1) continue;
        if (vif.mon_cb.rd_inc === 1'b1) begin
            item           =   rd_item::type_id::create("item");
            item.data      =   vif.mon_cb.rd_data;
            item.accepted  =   !vif.mon_cb.rd_empty;
            ap.write(item);
        end
    end
endtask

endclass