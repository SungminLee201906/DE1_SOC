class rd_seq extends uvm_sequence #(rd_item);

`uvm_object_utils(rd_seq)

int unsigned num_items = 20;

function new (string name = "rd_seq");
    super.new(name);
endfunction

task body ();
repeat(num_items) begin
    req  = rd_item::type_id::create("req");
    start_item(req);
    req.delay = $urandom_range(0, 5);   // random 0..5 (no solver license needed)
    finish_item(req);
    end

endtask

endclass
