class risc_v_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(risc_v_scoreboard)
   
  uvm_analysis_imp #(risc_v_sequence_item, risc_v_scoreboard) scoreboard_port; ////
  int unsigned store_count;
  
//--------------------------------------------------------
  //Constructor
//--------------------------------------------------------  
  function new(string name = "risc_v_scoreboard", uvm_component parent);
    super.new(name, parent);
    `uvm_info("scoreboard_class", "Constructor", UVM_HIGH)

  endfunction: new

  //--------------------------------------------------------
  //Build Phase
  //--------------------------------------------------------
  
  function void build_phase(uvm_phase phase);
  	super.build_phase(phase);
  	`uvm_info("scoreboard_class", "build phase", UVM_HIGH)
    scoreboard_port = new("scoreboard_port", this); ////
    
  endfunction: build_phase
  
  //--------------------------------------------------------
  //Connect Phase
  //-------------------------------------------------------- 
  
  function void connect_phase(uvm_phase phase);
  	super.connect_phase(phase);
    `uvm_info("scoreboard_class", "connect phase", UVM_HIGH)
  
  endfunction: connect_phase
  
  
  ////
  //--------------------------------------------------------
  //Write Method
  //--------------------------------------------------------
  function void write(risc_v_sequence_item item);
    compare(item);
  endfunction: write 
  ////
  
  //--------------------------------------------------------
  //Compare Method
  //--------------------------------------------------------
  function void compare(risc_v_sequence_item item);
    if (item.mem_wmask != 4'b0000) begin
      store_count++;

      case (store_count)
        1: begin
          if (item.mem_addr !== 32'h00000000 ||
              item.mem_wdata !== 32'h0000000c ||
              item.mem_wmask !== 4'hf) begin
            `uvm_error("scoreboard_class",
                       $sformatf("Store 1 mismatch: addr=0x%08h data=0x%08h wmask=0x%0h",
                                 item.mem_addr, item.mem_wdata, item.mem_wmask))
          end else begin
            `uvm_info("scoreboard_class", "Store 1 passed: x3 value 12 written to memory[0]", UVM_LOW)
          end
        end

        2: begin
          if (item.mem_addr !== 32'h00000004 ||
              item.mem_wdata !== 32'h0000000d ||
              item.mem_wmask !== 4'hf) begin
            `uvm_error("scoreboard_class",
                       $sformatf("Store 2 mismatch: addr=0x%08h data=0x%08h wmask=0x%0h",
                                 item.mem_addr, item.mem_wdata, item.mem_wmask))
          end else begin
            `uvm_info("scoreboard_class", "Store 2 passed: loaded 12, added 1, wrote 13 to memory[4]", UVM_LOW)
          end
        end

        default: begin
          `uvm_error("scoreboard_class",
                     $sformatf("Unexpected extra store: addr=0x%08h data=0x%08h wmask=0x%0h",
                               item.mem_addr, item.mem_wdata, item.mem_wmask))
        end
      endcase
    end
  endfunction: compare

  function void check_phase(uvm_phase phase);
    super.check_phase(phase);

    if (store_count != 2) begin
      `uvm_error("scoreboard_class",
                 $sformatf("Expected 2 stores, observed %0d", store_count))
    end
  endfunction: check_phase
 
endclass: risc_v_scoreboard
