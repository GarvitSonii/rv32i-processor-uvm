//decides what to do based on opcode
module control_unit(
    input [6:0] opcode,
    output reg RegWrite,
    output reg MemRead,
    output reg MemWrite,
    output reg MemtoReg,
    output reg ALUSrc,
    output reg Branch,
    output reg [1:0] ALUOp
);

// ALUOp:
// 00 → ADD (for load/store)
// 01 → SUB (for branch)
// 10 → R-type / I-type (use funct fields)

always @(*) begin
    // default values (VERY IMPORTANT)
    RegWrite = 0;
    MemRead  = 0;
    MemWrite = 0;
    MemtoReg = 0;
    ALUSrc   = 0;
    Branch   = 0;
    ALUOp    = 2'b00;

    case(opcode)

        // R-type (add, sub, and, etc.)
        7'b0110011: begin
            RegWrite = 1;
            ALUSrc   = 0;
            ALUOp    = 2'b10;
        end

        // I-type (addi, andi, etc.)
        7'b0010011: begin
            RegWrite = 1;
            ALUSrc   = 1;
            ALUOp    = 2'b10;
        end

        // Load (lw)
        7'b0000011: begin
            RegWrite = 1;
            MemRead  = 1;
            MemtoReg = 1;
            ALUSrc   = 1;
            ALUOp    = 2'b00;
        end

        // Store (sw)
        7'b0100011: begin
            MemWrite = 1;
            ALUSrc   = 1;
            ALUOp    = 2'b00;
        end

        // Branch (beq)
        7'b1100011: begin
            Branch = 1;
            ALUOp  = 2'b01;
        end

        default: begin
            // keep defaults
        end

    endcase
end

endmodule