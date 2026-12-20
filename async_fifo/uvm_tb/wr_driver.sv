class wr_driver extends uvm_driver#(wr_item);

`uvm_component_utils(wr_driver)

virtual wr_if vif;

function new(string name, uvm_component parent);
    super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual wr_if)::get(this, "", "vif", vif))
        `uvm_fatal("NOVIF", "wr_driver: virtual wr_if not set")
endfunction

task run_phase(uvm_phase phase);

vif.wr_inc <= 1'b0;
vif.wr_data <= '0;
wait (vif.wr_rst === 1'b0);

forever begin
   seq_item_port.get_next_item(req);
   repeat (req.delay) @(vif.drv_cb);
   vif.drv_cb.wr_inc <=1'b1;
   vif.drv_cb.wr_data <= req.data;
   @(vif.drv_cb);
   vif.drv_cb.wr_inc <= 1'b0;
   seq_item_port.item_done();
end

endtask

endclass