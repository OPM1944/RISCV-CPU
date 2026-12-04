
`include "riscv_defs.vh"

module control_unit (

    // Instruction fields
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,

    // Register and memory control
    output logic reg_write,
    output logic mem_read,
    output logic mem_write,

    // ALU control
    output logic alu_src,
    output logic [3:0] alu_ctrl,

    // Branch and jump control
    output logic branch,
    output logic jump,

    // Writeback selection
    output logic [1:0] wb_sel

);

    // ==========================================
    // Control Unit Logic
    // ==========================================

    always_comb begin

        // Default control signals
        // Safe state for unsupported instructions

        reg_write = 1'b0;
        mem_read  = 1'b0;
        mem_write = 1'b0;

        alu_src   = 1'b0;
        alu_ctrl  = `ALU_ADD;

        branch    = 1'b0;
        jump      = 1'b0;

        wb_sel    = `WB_ALU;


        // ======================================
        // Instruction decoding
        // ======================================

        case (opcode)

            // ----------------------------------
            // R-type: ADD, SUB, AND, OR
            // ----------------------------------

            `OPCODE_R_TYPE: begin

                case ({funct7, funct3})

                    // ADD
                    {7'b0000000, 3'b000}: begin
                        reg_write = 1'b1;
                        alu_ctrl  = `ALU_ADD;
                    end

                    // SUB
                    {7'b0100000, 3'b000}: begin
                        reg_write = 1'b1;
                        alu_ctrl  = `ALU_SUB;
                    end

                    // AND
                    {7'b0000000, 3'b111}: begin
                        reg_write = 1'b1;
                        alu_ctrl  = `ALU_AND;
                    end

                    // OR
                    {7'b0000000, 3'b110}: begin
                        reg_write = 1'b1;
                        alu_ctrl  = `ALU_OR;
                    end

                    // Unsupported R-type instruction
                    default: begin
                        // Keep default control signals
                    end

                endcase

            end


            // ----------------------------------
            // I-type: ADDI
            // ----------------------------------

            `OPCODE_I_TYPE: begin

                if (funct3 == 3'b000) begin

                    reg_write = 1'b1;
                    alu_src   = 1'b1;
                    alu_ctrl  = `ALU_ADD;

                end

            end


            // ----------------------------------
            // Load: LW
            // ----------------------------------

            `OPCODE_LOAD: begin

                if (funct3 == 3'b010) begin

                    reg_write = 1'b1;
                    mem_read  = 1'b1;

                    alu_src   = 1'b1;
                    alu_ctrl  = `ALU_ADD;

                    wb_sel    = `WB_MEM;

                end

            end


            // ----------------------------------
            // Store: SW
            // ----------------------------------

            `OPCODE_STORE: begin

                if (funct3 == 3'b010) begin

                    mem_write = 1'b1;

                    alu_src   = 1'b1;
                    alu_ctrl  = `ALU_ADD;

                end

            end


            // ----------------------------------
            // Branch: BEQ, BNE
            // ----------------------------------

            `OPCODE_BRANCH: begin

                case (funct3)

                    // BEQ
                    3'b000: begin
                        branch   = 1'b1;
                        alu_ctrl = `ALU_SUB;
                    end

                    // BNE
                    3'b001: begin
                        branch   = 1'b1;
                        alu_ctrl = `ALU_SUB;
                    end

                    default: begin
                        // Keep default control signals
                    end

                endcase

            end


            // ----------------------------------
            // JAL
            // ----------------------------------

            `OPCODE_JAL: begin

                reg_write = 1'b1;
                jump      = 1'b1;

                wb_sel    = `WB_PC4;

            end


            // ----------------------------------
            // Unsupported instruction
            // ----------------------------------

            default: begin
                // Keep default control signals
            end

        endcase

    end

endmodule
