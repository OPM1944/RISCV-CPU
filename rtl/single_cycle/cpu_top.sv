`include "riscv_defs.vh"

module cpu_top #(
    parameter IMEM_INIT_FILE = ""
) (
    input  logic        clk,
    input  logic        rst_n,
    output logic [31:0] debug_pc,
    output logic [31:0] debug_inst
);
    logic [31:0] pc_current, pc_next, pc_plus_4, pc_relative;
    logic [31:0] inst, imm;
    logic [6:0] opcode, funct7;
    logic [2:0] funct3;
    logic [4:0] rd, rs1, rs2;
    logic [31:0] rs1_data, rs2_data, rd_data;
    logic [31:0] alu_b, alu_result, mem_data;
    logic reg_write, mem_read, mem_write, alu_src, branch, jump, branch_taken;
    logic [3:0] alu_ctrl;
    logic [1:0] wb_sel;

    assign debug_pc = pc_current;
    assign debug_inst = inst;
    assign pc_plus_4 = pc_current + 32'd4;
    assign pc_relative = pc_current + imm;
    assign pc_next = (jump || branch_taken) ? pc_relative : pc_plus_4;

    pc_reg pc (.clk(clk), .rst_n(rst_n), .pc_next(pc_next), .pc_current(pc_current));
    inst_mem #(.INIT_FILE(IMEM_INIT_FILE)) imem (.addr(pc_current), .inst(inst));

    instr_decoder decoder (
        .inst(inst), .opcode(opcode), .rd(rd), .funct3(funct3),
        .rs1(rs1), .rs2(rs2), .funct7(funct7)
    );
    imm_gen immediate (.inst(inst), .imm(imm));
    control_unit control (
        .opcode(opcode), .funct3(funct3), .funct7(funct7), .reg_write(reg_write),
        .mem_read(mem_read), .mem_write(mem_write), .alu_src(alu_src),
        .branch(branch), .jump(jump), .alu_ctrl(alu_ctrl), .wb_sel(wb_sel)
    );
    reg_file rf (
        .clk(clk), .rst_n(rst_n), .we(reg_write && rst_n),
        .rs1_addr(rs1), .rs2_addr(rs2), .rd_addr(rd), .rd_data(rd_data),
        .rs1_data(rs1_data), .rs2_data(rs2_data)
    );
    mux2 alu_b_mux (.a(rs2_data), .b(imm), .sel(alu_src), .y(alu_b));
    alu execute (
        .a(rs1_data), .b(alu_b), .alu_ctrl(alu_ctrl), .result(alu_result), .zero()
    );
    branch_unit branch_compare (
        .branch(branch), .funct3(funct3), .rs1_data(rs1_data), .rs2_data(rs2_data),
        .branch_taken(branch_taken)
    );
    data_mem dmem (
        .clk(clk), .mem_read(mem_read), .mem_write(mem_write && rst_n),
        .addr(alu_result), .write_data(rs2_data), .read_data(mem_data)
    );

    always_comb begin
        case (wb_sel)
            `WB_ALU: rd_data = alu_result;
            `WB_MEM: rd_data = mem_data;
            `WB_PC4: rd_data = pc_plus_4;
            default: rd_data = 32'd0;
        endcase
    end
endmodule
