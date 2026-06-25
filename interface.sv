interface risc_v_interface(input logic clock);

  logic reset;

  logic [31:0] mem_addr;
  logic [31:0] mem_wdata;
  logic [3:0]  mem_wmask;
  logic [31:0] mem_rdata;
  logic        mem_rstrb;
  logic        mem_rbusy;
  logic        mem_wbusy;

endinterface: risc_v_interface
