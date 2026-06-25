class risc_v_sequencer extends uvm_sequencer#(risc_v_sequence_item);
  `uvm_component_utils(risc_v_sequencer)
  
  //--------------------------------------------------------
  //Constructor
  //--------------------------------------------------------  
  function new(string name = "risc_v_sequencer", uvm_component parent);
    super.new(name, parent);
    `uvm_info("sequencer_class", "Constructor", UVM_HIGH)

  endfunction: new

  //--------------------------------------------------------
  //Build Phase
  //--------------------------------------------------------
  
  function void build_phase(uvm_phase phase);
  	super.build_phase(phase);
  	`uvm_info("sequencer_class", "build phase", UVM_HIGH)
  
  endfunction: build_phase
  
  //--------------------------------------------------------
  //Connect Phase
  //-------------------------------------------------------- 
  
  function void connect_phase(uvm_phase phase);
  	super.connect_phase(phase);
    `uvm_info("sequencer_class", "connect phase", UVM_HIGH)
  
  endfunction: connect_phase

 
endclass: risc_v_sequencer
