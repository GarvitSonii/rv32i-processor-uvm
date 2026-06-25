//does add, sub, and, or, xor, shift, compare

module alu(
    input [31:0] a,
    input [31:0] b,
    input [3:0] alu_op,
    output reg [31:0] result,
    output zero
);

// ALU operations encoding
// 0000 → ADD
// 0001 → SUB
// 0010 → AND
// 0011 → OR
// 0100 → XOR
// 0101 → SLL
// 0110 → SRL
// 0111 → SRA
// 1000 → SLT

always @(*) begin
    case(alu_op)
        4'b0000: result = a + b;
        4'b0001: result = a - b;
        4'b0010: result = a & b;
        4'b0011: result = a | b;
        4'b0100: result = a ^ b;
        4'b0101: result = a << b[4:0];
        4'b0110: result = a >> b[4:0];
        4'b0111: result = $signed(a) >>> b[4:0];
        4'b1000: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
        default: result = 32'd0;
    endcase
end

// Zero flag (used for branch later)
assign zero = (result == 0);

endmodule