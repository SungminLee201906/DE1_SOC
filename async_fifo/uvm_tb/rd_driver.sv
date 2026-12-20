class rd_driver extends uvm_driver#(rd_item);

`uvm_component_utils(rd_driver)

virtual rd_if vif;

function new (string name, uvm_component parent);
    super.new(name, parent);
endfunction

function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual rd_if)::get(this, "", "vif", vif))
        `uvm_fatal("NOVIF", "rd_driver: virtual rd_if not set")
endfunction


task run_phase(uvm_phase phase);

vif.rd_inc <= '0;
wait(vif.rd_rst === 1'b0);

forever begin
    seq_item_port.get_next_item(req);
    repeat (req.delay) @(vif.drv_cb);
    vif.drv_cb.rd_inc <= 1'b1;
    @(vif.drv_cb);
    vif.drv_cb.rd_inc <= 1'b0;
    seq_item_port.item_done();
end

endtask


endclass