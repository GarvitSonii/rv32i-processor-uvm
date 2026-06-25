class risc_v_monitor extends uvm_monitor;
  `uvm_component_utils(risc_v_monitor)
  
  virtual risc_v_interface vif_monitor;
  risc_v_sequence_item item;
  
  uvm_analysis_port #(risc_v_sequence_item) monitor_port;
  
  //--------------------------------------------------------
  //Constructor
  //--------------------------------------------------------  
  function new(string name = "risc_v_monitor", uvm_component parent);
    super.new(name, parent);
    `uvm_info("monitor_class", "Constructor", UVM_HIGH)

  endfunction: new

  //--------------------------------------------------------
  //Build Phase
  //--------------------------------------------------------
  
  function void build_phase(uvm_phase phase);
  	super.build_phase(phase);
  	`uvm_info("monitor_class", "build phase", UVM_HIGH)
  	
    monitor_port = new("monitor_port", this);
    
    if(!uvm_config_db#(virtual risc_v_interface)::get(this, "*", "vif", vif_monitor)) 		begin
      `uvm_error("Monitor_class", "Can't get VIF from config DB")
    	end
    
  endfunction: build_phase
  
  //--------------------------------------------------------
  //Connect Phase
  //--------------------------------------------------------
  
  function void connect_phase(uvm_phase phase);
  	super.connect_phase(phase);
    `uvm_info("monitor_class", "connect phase", UVM_HIGH)
  
  endfunction: connect_phase

  //--------------------------------------------------------
  //Connect Phase
  //--------------------------------------------------------
  
  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    `uvm_info("monitor_class", "run_phase", UVM_HIGH)

    ////
    
    forever begin
      item = risc_v_sequence_item::type_id::create("item");
      
      wait(vif_monitor.reset);
      
      // sample memory-response side
      @(negedge vif_monitor.clock);
      item.reset     = vif_monitor.reset;
      item.mem_rdata = vif_monitor.mem_rdata;
      item.mem_rbusy = vif_monitor.mem_rbusy;
      item.mem_wbusy = vif_monitor.mem_wbusy;
      
      // sample processor bus outputs
      item.mem_addr  = vif_monitor.mem_addr;
      item.mem_wdata = vif_monitor.mem_wdata;
      item.mem_wmask = vif_monitor.mem_wmask;
      item.mem_rstrb = vif_monitor.mem_rstrb;
      
      // send item to scoreboard
      monitor_port.write(item);
    end

    ////
    
    
  endtask: run_phase
 
endclass: risc_v_monitor
