module reg_file (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        we,
    input  logic [4:0]  rs1_addr, rs2_addr, rd_addr,
    input  logic [31:0] rd_data,
    output logic [31:0] rs1_data, rs2_data
);
    logic [31:0] regs [0:31];

    assign rs1_data = (rs1_addr == 0) ? 32'd0 : regs[rs1_addr];
    assign rs2_data = (rs2_addr == 0) ? 32'd0 : regs[rs2_addr];

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            for (int i = 0; i < 32; i = i + 1)
                regs[i] <= 32'd0;
        end else if (we && rd_addr != 0) begin
            regs[rd_addr] <= rd_data;
        end
    end
endmodule