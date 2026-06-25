class risc_v_driver extends uvm_driver#(risc_v_sequence_item);
  `uvm_component_utils(risc_v_driver)
  
  virtual risc_v_interface vif_driver;
  risc_v_sequence_item item;
  bit [31:0] memory [0:255];
  
  //--------------------------------------------------------
  //Constructor
  //--------------------------------------------------------  
  function new(string name = "risc_v_driver", uvm_component parent);
    super.new(name, parent);
    `uvm_info("driver_class", "Constructor", UVM_HIGH)

  endfunction: new

  //--------------------------------------------------------
  //Build Phase
  //--------------------------------------------------------
  
  function void build_phase(uvm_phase phase);
  	super.build_phase(phase);
  	`uvm_info("driver_class", "build phase", UVM_HIGH)
  	
    if(!uvm_config_db#(virtual risc_v_interface)::get(this, "*", "vif", vif_driver)) 		begin
      	 `uvm_error("Driver_class", "Can't get VIF from config DB")
    	end
    
  endfunction: build_phase
  
  //--------------------------------------------------------
  //Connect Phase
  //-------------------------------------------------------- 
  
  function void connect_phase(uvm_phase phase);
  	super.connect_phase(phase);
    `uvm_info("driver_class", "connect phase", UVM_HIGH)
  
  endfunction: connect_phase

  //--------------------------------------------------------
  //Run Phase
  //--------------------------------------------------------   
  
  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    `uvm_info("driver_class", "run_phase", UVM_HIGH)
    
    ////
    
    init_memory();

    item = risc_v_sequence_item::type_id::create("item");
    seq_item_port.get_next_item(item);
    drive_reset(item.reset);
    seq_item_port.item_done();

    item = risc_v_sequence_item::type_id::create("item");
    seq_item_port.get_next_item(item);
    drive_reset(item.reset);
    seq_item_port.item_done();

    forever begin
      drive_memory();
    end
    
    ////
    
  endtask: run_phase
  
  ////

  //--------------------------------------------------------
  //[Method] Drive
  //--------------------------------------------------------
  task drive_reset(bit reset_value);
    @(posedge vif_driver.clock);
    vif_driver.reset <= reset_value;
  endtask: drive_reset

  function void init_memory();
    foreach (memory[i]) begin
      memory[i] = 32'h00000013; // nop
    end

    memory[0] = 32'h00500093; // addi x1, x0, 5
    memory[1] = 32'h00700113; // addi x2, x0, 7
    memory[2] = 32'h002081b3; // add  x3, x1, x2
    memory[3] = 32'h00302023; // sw   x3, 0(x0)
    memory[4] = 32'h00002203; // lw   x4, 0(x0)
    memory[5] = 32'h00120293; // addi x5, x4, 1
    memory[6] = 32'h00502223; // sw   x5, 4(x0)
    memory[7] = 32'h00000063; // beq  x0, x0, 0
  endfunction: init_memory

  task drive_memory();
    @(negedge vif_driver.clock);
    vif_driver.mem_rbusy <= 1'b0;
    vif_driver.mem_wbusy <= 1'b0;

    if (vif_driver.mem_wmask != 4'b0000) begin
      write_word(vif_driver.mem_addr, vif_driver.mem_wdata, vif_driver.mem_wmask);
    end

    vif_driver.mem_rdata <= memory[vif_driver.mem_addr[9:2]];
  endtask: drive_memory

  function void write_word(bit [31:0] addr, bit [31:0] data, bit [3:0] wmask);
    bit [31:0] old_word;

    old_word = memory[addr[9:2]];
    if (wmask[0]) old_word[7:0]   = data[7:0];
    if (wmask[1]) old_word[15:8]  = data[15:8];
    if (wmask[2]) old_word[23:16] = data[23:16];
    if (wmask[3]) old_word[31:24] = data[31:24];
    memory[addr[9:2]] = old_word;
  endfunction: write_word
   
  ////
 
endclass: risc_v_driver
