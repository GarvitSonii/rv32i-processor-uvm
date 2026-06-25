module riscv_processor #(
    parameter ADDR_WIDTH = 32,
    parameter RESET_ADDR = 32'd0
)(
    input clk,
    input reset,
    output [31:0] mem_addr,    // address bus [cite: 9, 10]
    output [31:0] mem_wdata,   // data to be written [cite: 12, 15]
    output [3:0]  mem_wmask,   // write mask for 4 bytes [cite: 14, 15]
    input  [31:0] mem_rdata,   // input for data and instr [cite: 16, 24]
    output mem_rstrb,          // initiate memory read [cite: 17, 24]
    input  mem_rbusy,          // memory busy reading [cite: 18, 24]
    input  mem_wbusy           // memory busy writing [cite: 19, 24]
);

    // State Definitions
    localparam S_FETCH_REQ  = 2'd0;
    localparam S_FETCH_WAIT = 2'd1;
    localparam S_EXECUTE    = 2'd2;
    localparam S_LOAD_WAIT  = 2'd3;

    // Opcodes per Specification 
    localparam OPCODE_OP     = 7'b0110011;
    localparam OPCODE_OP_IMM = 7'b0010011;
    localparam OPCODE_LOAD   = 7'b0000011;
    localparam OPCODE_STORE  = 7'b0100011;
    localparam OPCODE_BRANCH = 7'b1100011;
    localparam OPCODE_JALR   = 7'b1100111;
    localparam OPCODE_JAL    = 7'b1101111;
    localparam OPCODE_LUI    = 7'b0110111;
    localparam OPCODE_AUIPC  = 7'b0010111;

    reg [1:0] state;
    reg [31:0] pc, instruction;
    reg [31:0] regs [0:31];
    
    // Latches for Load operations
    reg [31:0] pending_load_addr;
    reg [31:0] pending_next_pc;
    reg [4:0]  pending_load_rd;
    reg [2:0]  pending_load_funct3;

    // Decoding
    wire [6:0] opcode = instruction[6:0];
    wire [4:0] rd     = instruction[11:7];
    wire [2:0] funct3 = instruction[14:12];
    wire [4:0] rs1    = instruction[19:15];
    wire [4:0] rs2    = instruction[24:20];
    wire [6:0] funct7 = instruction[31:25];

    wire [31:0] rs1_data = (rs1 == 0) ? 32'd0 : regs[rs1];
    wire [31:0] rs2_data = (rs2 == 0) ? 32'd0 : regs[rs2];
    wire signed [31:0] rs1_signed = rs1_data;
    wire signed [31:0] rs2_signed = rs2_data;

    // Immediate Generation 
    wire [31:0] imm_i = {{20{instruction[31]}}, instruction[31:20]};
    wire [31:0] imm_s = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
    wire [31:0] imm_b = {{19{instruction[31]}}, instruction[31], instruction[7], instruction[30:25], instruction[11:8], 1'b0};
    wire [31:0] imm_u = {instruction[31:12], 12'b0};
    wire [31:0] imm_j = {{11{instruction[31]}}, instruction[31], instruction[19:12], instruction[20], instruction[30:21], 1'b0};
    wire signed [31:0] imm_i_signed = imm_i;

    // Execution Logic
    reg [31:0] exec_mem_addr, exec_mem_wdata, exec_write_data, exec_next_pc;
    reg [3:0]  exec_mem_wmask;
    reg exec_reg_write, exec_is_load;

    assign mem_addr  = (state == S_FETCH_REQ || state == S_FETCH_WAIT) ? pc :
                       (state == S_EXECUTE) ? exec_mem_addr :
                       (state == S_LOAD_WAIT) ? pending_load_addr : 32'd0;
    assign mem_wdata = exec_mem_wdata;
    assign mem_wmask = (state == S_EXECUTE) ? exec_mem_wmask : 4'b0000;
    assign mem_rstrb = (state == S_FETCH_REQ) ||
                       (state == S_EXECUTE && exec_is_load) ||
                       (state == S_LOAD_WAIT && mem_rbusy);

    always @(*) begin
        exec_mem_addr = 32'd0; exec_mem_wdata = 32'd0; exec_mem_wmask = 4'b0000;
        exec_reg_write = 1'b0; exec_write_data = 32'd0; exec_is_load = 1'b0;
        exec_next_pc = pc + 4;

        case (opcode)
            OPCODE_OP: begin
                exec_reg_write = 1'b1;
                case (funct3)
                    3'b000: exec_write_data = funct7[5] ? (rs1_data - rs2_data) : (rs1_data + rs2_data);
                    3'b001: exec_write_data = rs1_data << rs2_data[4:0];
                    3'b010: exec_write_data = (rs1_signed < rs2_signed) ? 32'd1 : 32'd0;
                    3'b011: exec_write_data = (rs1_data < rs2_data) ? 32'd1 : 32'd0;
                    3'b100: exec_write_data = rs1_data ^ rs2_data;
                    3'b101: begin
                        if (funct7[5])
                            exec_write_data = rs1_signed >>> rs2_data[4:0];
                        else
                            exec_write_data = rs1_data >> rs2_data[4:0];
                    end
                    3'b110: exec_write_data = rs1_data | rs2_data;
                    3'b111: exec_write_data = rs1_data & rs2_data;
                endcase
            end
            OPCODE_OP_IMM: begin
                exec_reg_write = 1'b1;
                case (funct3)
                    3'b000: exec_write_data = rs1_data + imm_i;
                    3'b001: exec_write_data = rs1_data << instruction[24:20];
                    3'b010: exec_write_data = (rs1_signed < imm_i_signed) ? 32'd1 : 32'd0;
                    3'b011: exec_write_data = (rs1_data < imm_i) ? 32'd1 : 32'd0;
                    3'b100: exec_write_data = rs1_data ^ imm_i;
                    3'b101: begin
                        if (instruction[30])
                            exec_write_data = rs1_signed >>> instruction[24:20];
                        else
                            exec_write_data = rs1_data >> instruction[24:20];
                    end
                    3'b110: exec_write_data = rs1_data | imm_i;
                    3'b111: exec_write_data = rs1_data & imm_i;
                endcase
            end
            OPCODE_LOAD: begin
                exec_is_load = 1'b1;
                exec_mem_addr = rs1_data + imm_i;
            end
            OPCODE_STORE: begin
                exec_mem_addr = rs1_data + imm_s;
                case (funct3)
                    3'b000: begin // SB 
                        exec_mem_wdata = {4{rs2_data[7:0]}};
                        exec_mem_wmask = 4'b0001 << exec_mem_addr[1:0];
                    end
                    3'b001: begin // SH 
                        exec_mem_wdata = {2{rs2_data[15:0]}};
                        exec_mem_wmask = exec_mem_addr[1] ? 4'b1100 : 4'b0011;
                    end
                    3'b010: begin // SW 
                        exec_mem_wdata = rs2_data;
                        exec_mem_wmask = 4'b1111;
                    end
                endcase
            end
            OPCODE_BRANCH: begin
                case (funct3)
                    3'b000: exec_next_pc = (rs1_data == rs2_data) ? (pc + imm_b) : (pc + 4);
                    3'b001: exec_next_pc = (rs1_data != rs2_data) ? (pc + imm_b) : (pc + 4);
                    3'b100: exec_next_pc = (rs1_signed < rs2_signed) ? (pc + imm_b) : (pc + 4);
                    3'b101: exec_next_pc = (rs1_signed >= rs2_signed) ? (pc + imm_b) : (pc + 4);
                    3'b110: exec_next_pc = (rs1_data < rs2_data) ? (pc + imm_b) : (pc + 4);
                    3'b111: exec_next_pc = (rs1_data >= rs2_data) ? (pc + imm_b) : (pc + 4);
                endcase
            end
            OPCODE_JAL: begin
                exec_reg_write = 1'b1;
                exec_write_data = pc + 4;
                exec_next_pc = pc + imm_j;
            end
            OPCODE_JALR: begin
                exec_reg_write = 1'b1;
                exec_write_data = pc + 4;
                exec_next_pc = (rs1_data + imm_i) & ~32'd1; // Clear LSB per spec 
            end
            OPCODE_LUI: begin
                exec_reg_write = 1'b1;
                exec_write_data = imm_u;
            end
            OPCODE_AUIPC: begin
                exec_reg_write = 1'b1;
                exec_write_data = pc + imm_u;
            end
        endcase
    end

    // Load Data Handling
    reg [31:0] load_val;
    always @(*) begin
        load_val = 32'd0;
        case (pending_load_funct3)
            3'b000: begin // LB 
                case (pending_load_addr[1:0])
                    2'b00: load_val = {{24{mem_rdata[7]}}, mem_rdata[7:0]};
                    2'b01: load_val = {{24{mem_rdata[15]}}, mem_rdata[15:8]};
                    2'b10: load_val = {{24{mem_rdata[23]}}, mem_rdata[23:16]};
                    2'b11: load_val = {{24{mem_rdata[31]}}, mem_rdata[31:24]};
                endcase
            end
            3'b001: begin // LH 
                load_val = pending_load_addr[1] ? {{16{mem_rdata[31]}}, mem_rdata[31:16]} : {{16{mem_rdata[15]}}, mem_rdata[15:0]};
            end
            3'b010: load_val = mem_rdata; // LW 
            3'b100: begin // LBU 
                case (pending_load_addr[1:0])
                    2'b00: load_val = {24'd0, mem_rdata[7:0]};
                    2'b01: load_val = {24'd0, mem_rdata[15:8]};
                    2'b10: load_val = {24'd0, mem_rdata[23:16]};
                    2'b11: load_val = {24'd0, mem_rdata[31:24]};
                endcase
            end
            3'b101: load_val = pending_load_addr[1] ? {16'd0, mem_rdata[31:16]} : {16'd0, mem_rdata[15:0]}; // LHU 
        endcase
    end

    // Sequential Logic
    integer i;
    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            state <= S_FETCH_REQ;
            pc <= RESET_ADDR;
            instruction <= 32'h00000013; // NOP
            for (i = 0; i < 32; i = i + 1) regs[i] <= 32'd0;
        end else begin
            case (state)
                S_FETCH_REQ: if (!mem_rbusy) state <= S_FETCH_WAIT;
                S_FETCH_WAIT: if (!mem_rbusy) begin
                    instruction <= mem_rdata;
                    state <= S_EXECUTE;
                end
                S_EXECUTE: begin
                    if (exec_reg_write && rd != 0) regs[rd] <= exec_write_data;
                    if (exec_is_load) begin
                        pending_load_addr <= exec_mem_addr;
                        pending_load_rd <= rd;
                        pending_load_funct3 <= funct3;
                        pending_next_pc <= pc + 4;
                        state <= S_LOAD_WAIT;
                    end else if (!mem_wbusy) begin
                        pc <= exec_next_pc;
                        state <= S_FETCH_REQ;
                    end
                end
                S_LOAD_WAIT: if (!mem_rbusy) begin
                    if (pending_load_rd != 0) regs[pending_load_rd] <= load_val;
                    pc <= pending_next_pc;
                    state <= S_FETCH_REQ;
                end
            endcase
            regs[0] <= 32'd0; // Ensure x0 is hardwired 
        end
    end
endmodule
