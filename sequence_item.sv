// Object Class

class risc_v_sequence_item extends uvm_sequence_item;
  `uvm_object_utils(risc_v_sequence_item)
  
  //--------------------------------------------------------
  //Instantiation
  //--------------------------------------------------------
  
  rand bit        reset;

  bit [31:0] mem_addr;
  bit [31:0] mem_wdata;
  bit [3:0]  mem_wmask;
  bit        mem_rstrb;
  
  //--------------------------------------------------------
  //Default Constraints
  //--------------------------------------------------------
  
  bit [31:0] mem_rdata;
  bit        mem_rbusy;
  bit        mem_wbusy;
  
  //--------------------------------------------------------
  //Constructor
  //--------------------------------------------------------
  function new(string name = "risc_v_sequence_item");
    super.new(name);

  endfunction: new  
  
  
endclass: risc_v_sequence_item
