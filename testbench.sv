// RISC-V Verification
// Date: 17 April 2026
// Kishan Singh: 22117070
// Garvit Soni: 22116033
// Ayush Pandey: 231170??

`timescale 1ns/1ns

import uvm_pkg::*;
`include "uvm_macros.svh"


//-------------------------------------------------------
// Include Files
//-------------------------------------------------------

`include "interface.sv"
`include "sequence_item.sv"
`include "sequence.sv"
`include "sequencer.sv"
`include "driver.sv"
`include "monitor.sv"
`include "agent.sv"
`include "scoreboard.sv"
`include "env.sv"
`include "test.sv"


module top;
  
  //--------------------------------------------------------
  //Instantiation
  //--------------------------------------------------------

  logic clock;  
  
  risc_v_interface intf(.clock(clock));
  
  riscv_processor dut(
    .clk       (clock),
    .reset     (intf.reset),
    .mem_addr  (intf.mem_addr),
    .mem_wdata (intf.mem_wdata),
    .mem_wmask (intf.mem_wmask),
    .mem_rdata (intf.mem_rdata),
    .mem_rstrb (intf.mem_rstrb),
    .mem_rbusy (intf.mem_rbusy),
    .mem_wbusy (intf.mem_wbusy)
  );
  
  initial begin
    intf.reset     = 1'b0;
    intf.mem_rdata = 32'h00000013;
    intf.mem_rbusy = 1'b0;
    intf.mem_wbusy = 1'b0;
  end


  //--------------------------------------------------------
  //Interface Setting
  //--------------------------------------------------------  
  initial begin
    uvm_config_db # (virtual risc_v_interface)::set(null, "*", "vif", intf); 
  end
  
  
  //--------------------------------------------------------
  //Start The Test
  //--------------------------------------------------------
  initial begin
    run_test("risc_v_test");
  end
  
  
  //--------------------------------------------------------
  //Clock Generation
  //--------------------------------------------------------
  initial begin
    clock = 0;
    #5;
    forever begin
      clock = ~clock;
      #2;
    end
  end
  
  
  //--------------------------------------------------------
  //Maximum Simulation Time
  //--------------------------------------------------------
  initial begin
    #5000;
    $display("Sorry! Ran out of clock cycles!");
    $finish();
  end
  
  
  //--------------------------------------------------------
  //Generate Waveforms
  //--------------------------------------------------------
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, top);
  end
  
  
  
endmodule: top
