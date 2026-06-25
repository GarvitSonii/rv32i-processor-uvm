class risc_v_agent extends uvm_agent;
  `uvm_component_utils(risc_v_agent)
  
  risc_v_driver driver;
  risc_v_monitor monitor;
  risc_v_sequencer sequencer;
  
  //--------------------------------------------------------
  //Constructor
  //--------------------------------------------------------
  function new(string name = "risc_v_agent", uvm_component parent);
    super.new(name, parent);
    `uvm_info("agent_class", "Constructor", UVM_HIGH)

  endfunction: new

  //--------------------------------------------------------
  //Build Phase
  //--------------------------------------------------------
  
  function void build_phase(uvm_phase phase);
  	super.build_phase(phase);
  	`uvm_info("agent_class", "build phase", UVM_HIGH)
  
    driver = risc_v_driver::type_id::create("driver", this);
    monitor = risc_v_monitor::type_id::create("monitor", this);
    sequencer = risc_v_sequencer::type_id::create("sequencer", this);
    
    
  endfunction: build_phase
  
  //--------------------------------------------------------
  //Connect Phase
  //--------------------------------------------------------
  
  function void connect_phase(uvm_phase phase);
  	super.connect_phase(phase);
    `uvm_info("agent_class", "connect phase", UVM_HIGH)
    driver.seq_item_port.connect(sequencer.seq_item_export); ////
    
    
  endfunction: connect_phase

  //--------------------------------------------------------
  //Run Phase
  //--------------------------------------------------------
  
  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    `uvm_info("agent_class", "run_phase", UVM_HIGH)
    
  endtask: run_phase
 
endclass: risc_v_agent
