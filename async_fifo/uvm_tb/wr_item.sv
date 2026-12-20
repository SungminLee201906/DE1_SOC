class wr_item extends uvm_sequence_item;

  `uvm_object_utils(wr_item)

  rand bit [7:0]    data;      // byte to write
  rand int unsigned delay;     // idle wr_clk cycles before this write
  bit               accepted;  // set by monitor: 1 if DUT took it (not full)

  constraint c_delay { soft delay inside {[0:5]}; }

  function new(string name = "wr_item");
    super.new(name);
  endfunction

  function string convert2string();
    return $sformatf("data=0x%02h delay=%0d accepted=%0b", data, delay, accepted);
  endfunction

endclass
