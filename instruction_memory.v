//takes PC → gives instruction
module instruction_memory(
    input [31:0] addr,          // PC
    output [31:0] instruction   // fetched instruction
);

// 256 words of memory (can change size later)
reg [31:0] mem [0:255];

// Fetch instruction (word aligned → ignore last 2 bits)
assign instruction = mem[addr[9:2]];

endmodule