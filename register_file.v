//32 registers (x0–x31)
//2 read ports + 1 write port

module register_file(
    input clk,
    input reg_write,
    input [4:0] rs1, rs2, rd,
    input [31:0] write_data,
    output [31:0] read_data1,
    output [31:0] read_data2
);

// 32 registers (x0 to x31)
reg [31:0] regs [0:31];

// Read ports (combinational)
assign read_data1 = (rs1 == 0) ? 32'd0 : regs[rs1];
assign read_data2 = (rs2 == 0) ? 32'd0 : regs[rs2];

// Write port (sequential)
always @(posedge clk) begin
    if (reg_write && rd != 0) begin
        regs[rd] <= write_data;
    end
end

endmodule