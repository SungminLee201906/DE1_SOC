class wr_monitor extends uvm_monitor;

`uvm_component_utils(wr_monitor)

virtual wr_if vif;
uvm_analysis_port #(wr_item) ap;

function new (string name, uvm_component parent);
    super.new(name,parent);
    ap = new("ap", this);
endfunction

function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual wr_if)::get(this, "", "vif", vif))
        `uvm_fatal("NOVIF", "wr_monitor: virtual wr_if not set")
endfunction

task run_phase(uvm_phase phase);
    wr_item item;
    forever begin
        @(vif.mon_cb);
        if (vif.mon_cb.wr_rst === 1'b1) continue;
        if (vif.mon_cb.wr_inc === 1'b1) begin
            item           =   wr_item::type_id::create("item");
            item.data      =   vif.mon_cb.wr_data;
            item.accepted  =   !vif.mon_cb.wr_full;
            ap.write(item);
        end
    end
endtask

endclass