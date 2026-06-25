class risc_v_env extends uvm_env;
  `uvm_component_utils(risc_v_env)
  
  risc_v_agent agent;
  risc_v_scoreboard scoreboard; ////
  

  //--------------------------------------------------------
  //Constructor
  //--------------------------------------------------------  
  function new(string name = "risc_v_env", uvm_component parent);
    super.new(name, parent);
    `uvm_info("env_class", "Constructor", UVM_HIGH)

  endfunction: new

  //--------------------------------------------------------
  //Build Phase
  //--------------------------------------------------------
  
  function void build_phase(uvm_phase phase);
  	super.build_phase(phase);
    `uvm_info("env_class", "build phase", UVM_HIGH)
  
    agent = risc_v_agent::type_id::create("agent", this);
    scoreboard = risc_v_scoreboard::type_id::create("scoreboard", this); ////
    
  endfunction: build_phase
  
  //--------------------------------------------------------
  //Connect Phase
  //-------------------------------------------------------- 
  
  function void connect_phase(uvm_phase phase);
  	super.connect_phase(phase);
    `uvm_info("env_class", "connect phase", UVM_HIGH)
    
    agent.monitor.monitor_port.connect(scoreboard.scoreboard_port); ////
  
  endfunction: connect_phase

  //--------------------------------------------------------
  //Run Phase
  //--------------------------------------------------------   
  
  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    `uvm_info("env_class", "run_phase", UVM_HIGH)
    
  endtask: run_phase
 
endclass: risc_v_env
