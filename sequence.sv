// Object Class

class risc_v_base_sequence extends uvm_sequence#(risc_v_sequence_item);
  `uvm_object_utils(risc_v_base_sequence)
  
  risc_v_sequence_item item;
  
  //--------------------------------------------------------
  //Constructor
  //--------------------------------------------------------
  function new(string name= "risc_v_base_sequence");
    super.new(name);
    `uvm_info("BASE_SEQ", "Inside Constructor!", UVM_HIGH)
  endfunction 
  
  //--------------------------------------------------------
  //Body Task
  //--------------------------------------------------------
  task body();
    `uvm_info("base_seq", "Inside body task", UVM_HIGH)
    
    item = risc_v_sequence_item::type_id::create("item");
    start_item(item);
    item.reset = 1'b0;
    finish_item(item);
  endtask: body
endclass: risc_v_base_sequence


class risc_v_test_sequence extends uvm_sequence#(risc_v_sequence_item);

  `uvm_object_utils(risc_v_test_sequence)
  
  risc_v_sequence_item item;
  
  //--------------------------------------------------------
  //Constructor
  //--------------------------------------------------------
  function new(string name= "risc_v_test_sequence");
    super.new(name);
    `uvm_info("TEST_SEQ", "Inside Constructor!", UVM_HIGH)
  endfunction 
  
  //--------------------------------------------------------
  //Body Task
  //--------------------------------------------------------
  task body();
    `uvm_info("test_seq", "Inside body task", UVM_HIGH)
    
    item = risc_v_sequence_item::type_id::create("item");
    start_item(item);
    item.reset = 1'b1;
    finish_item(item);
  endtask: body


endclass: risc_v_test_sequence
