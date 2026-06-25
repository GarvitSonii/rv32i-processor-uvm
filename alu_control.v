//maps funct3/funct7 → ALU operation
module alu_control(
    input [1:0] ALUOp,
    input [2:0] funct3,
    input [6:0] funct7,
    output reg [3:0] alu_op
);

// Same encoding as ALU:
// 0000 ADD
// 0001 SUB
// 0010 AND
// 0011 OR
// 0100 XOR
// 0101 SLL
// 0110 SRL
// 0111 SRA
// 1000 SLT

always @(*) begin
    case(ALUOp)

        // Load/Store → ADD
        2'b00: alu_op = 4'b0000;

        // Branch → SUB (for comparison)
        2'b01: alu_op = 4'b0001;

        // R-type / I-type
        2'b10: begin
            case(funct3)

                3'b000: begin
                    if (funct7 == 7'b0100000)
                        alu_op = 4'b0001; // SUB
                    else
                        alu_op = 4'b0000; // ADD
                end

                3'b111: alu_op = 4'b0010; // AND
                3'b110: alu_op = 4'b0011; // OR
                3'b100: alu_op = 4'b0100; // XOR
                3'b001: alu_op = 4'b0101; // SLL
                3'b101: begin
                    if (funct7 == 7'b0100000)
                        alu_op = 4'b0111; // SRA
                    else
                        alu_op = 4'b0110; // SRL
                end
                3'b010: alu_op = 4'b1000; // SLT

                default: alu_op = 4'b0000;
            endcase
        end

        default: alu_op = 4'b0000;

    endcase
end

endmodule