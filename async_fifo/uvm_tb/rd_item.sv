class rd_item extends uvm_sequence_item;

  `uvm_object_utils(rd_item)

  rand int unsigned delay;     // idle rd_clk cycles before this read
  bit [7:0]         data;      // set by monitor: byte that was popped
  bit               accepted;  // set by monitor: 1 if a pop happened (not empty)

  constraint c_delay { soft delay inside {[0:5]}; }

  function new(string name = "rd_item");
    super.new(name);
  endfunction

  function string convert2string();
    return $sformatf("data=0x%02h delay=%0d accepted=%0b", data, delay, accepted);
  endfunction

endclass
