class risc_v_test extends uvm_test; // to get simulation phases, uvm_info etc
  `uvm_component_utils(risc_v_test)// Register to the UVM factory so tht I can use create()
  
  risc_v_env env;
  risc_v_base_sequence reset_seq; ////
  risc_v_test_sequence test_seq;  ////
  
  //--------------------------------------------------------
  //Constructor
  //--------------------------------------------------------  
  function new(string name = "risc_v_test", uvm_component parent);
    super.new(name, parent);
    `uvm_info("test_class", "Constructor", UVM_HIGH)
  endfunction: new

  //--------------------------------------------------------
  //Build Phase
  //--------------------------------------------------------
  
  function void build_phase(uvm_phase phase);
  	super.build_phase(phase);
  	`uvm_info("test_class", "build phase", UVM_HIGH)
  	
    env = risc_v_env::type_id::create("env", this);
    
  endfunction: build_phase
  
  //--------------------------------------------------------
  //Connect Phase
  //--------------------------------------------------------
  
  function void connect_phase(uvm_phase phase);
  	super.connect_phase(phase);
    `uvm_info("test_class", "connect phase", UVM_HIGH)
  
  endfunction: connect_phase

  //--------------------------------------------------------
  //Run Phase
  //--------------------------------------------------------
  
  
  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    `uvm_info("test_class", "run phase", UVM_HIGH)
    
    ////
    phase.raise_objection(this);

    //reset_seq
    reset_seq = risc_v_base_sequence::type_id::create("reset_seq");
    reset_seq.start(env.agent.sequencer);
    #20;

    test_seq = risc_v_test_sequence::type_id::create("test_seq");
    test_seq.start(env.agent.sequencer);

    #300;
    
    phase.drop_objection(this);   
    ////
    
  endtask: run_phase
 
endclass: risc_v_test
