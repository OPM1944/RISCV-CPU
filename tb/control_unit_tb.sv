
`timescale 1ns/1ps

`include "riscv_defs.vh"

module control_unit_tb;

    // ==========================================
    // 1. Testbench signals
    // ==========================================

    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;

    logic reg_write;
    logic mem_read;
    logic mem_write;

    logic alu_src;
    logic [3:0] alu_ctrl;

    logic branch;
    logic jump;

    logic [1:0] wb_sel;

    integer test_count;

    // ==========================================
    // 2. Instantiate Control Unit
    // ==========================================

    control_unit dut (
        .opcode    (opcode),
        .funct3    (funct3),
        .funct7    (funct7),

        .reg_write (reg_write),
        .mem_read  (mem_read),
        .mem_write (mem_write),

        .alu_src   (alu_src),
        .alu_ctrl  (alu_ctrl),

        .branch    (branch),
        .jump      (jump),

        .wb_sel    (wb_sel)
    );

    // ==========================================
    // 3. Test task
    // ==========================================

    task automatic check_case(
        input string name,

        input logic [6:0] op,
        input logic [2:0] f3,
        input logic [6:0] f7,

        input logic exp_reg_write,
        input logic exp_mem_read,
        input logic exp_mem_write,

        input logic exp_alu_src,
        input logic [3:0] exp_alu_ctrl,

        input logic exp_branch,
        input logic exp_jump,

        input logic [1:0] exp_wb_sel
    );

        begin

            opcode = op;
            funct3 = f3;
            funct7 = f7;

            #10;

            if (
                reg_write !== exp_reg_write ||
                mem_read  !== exp_mem_read  ||
                mem_write !== exp_mem_write ||
                alu_src   !== exp_alu_src ||
                alu_ctrl  !== exp_alu_ctrl ||
                branch    !== exp_branch ||
                jump      !== exp_jump ||
                wb_sel    !== exp_wb_sel
            ) begin

                $display("FAIL: %s", name);

                $display(
                    "Actual: reg_write=%b mem_read=%b mem_write=%b alu_src=%b alu_ctrl=%b branch=%b jump=%b wb_sel=%b",
                    reg_write, mem_read, mem_write,
                    alu_src, alu_ctrl, branch, jump, wb_sel
                );

                $fatal(1, "Control Unit test failed!");

            end

            else begin

                test_count = test_count + 1;

                $display("PASS: %s", name);

            end

        end

    endtask

    // ==========================================
    // 4. Main test sequence
    // ==========================================

    initial begin

        test_count = 0;

        // Generate waveform
        $dumpfile("results/control_unit.vcd");
        $dumpvars(0, control_unit_tb);
        
        $display("--------------------------------");
        $display(" CONTROL UNIT TEST START");
        $display("--------------------------------");


        // --------------------------------------
        // R-type instructions
        // --------------------------------------

        check_case(
            "ADD",
            `OPCODE_R_TYPE, 3'b000, 7'b0000000,
            1, 0, 0, 0, `ALU_ADD, 0, 0, `WB_ALU
        );

        check_case(
            "SUB",
            `OPCODE_R_TYPE, 3'b000, 7'b0100000,
            1, 0, 0, 0, `ALU_SUB, 0, 0, `WB_ALU
        );

        check_case(
            "AND",
            `OPCODE_R_TYPE, 3'b111, 7'b0000000,
            1, 0, 0, 0, `ALU_AND, 0, 0, `WB_ALU
        );

        check_case(
            "OR",
            `OPCODE_R_TYPE, 3'b110, 7'b0000000,
            1, 0, 0, 0, `ALU_OR, 0, 0, `WB_ALU
        );

        // --------------------------------------
        // I-type instruction
        // --------------------------------------

        check_case(
            "ADDI",
            `OPCODE_I_TYPE, 3'b000, 7'b0000000,
            1, 0, 0, 1, `ALU_ADD, 0, 0, `WB_ALU
        );

        // --------------------------------------
        // Load instruction
        // --------------------------------------

        check_case(
            "LW",
            `OPCODE_LOAD, 3'b010, 7'b0000000,
            1, 1, 0, 1, `ALU_ADD, 0, 0, `WB_MEM
        );

        // --------------------------------------
        // Store instruction
        // --------------------------------------

        check_case(
            "SW",
            `OPCODE_STORE, 3'b010, 7'b0000000,
            0, 0, 1, 1, `ALU_ADD, 0, 0, `WB_ALU
        );

        // --------------------------------------
        // Branch instructions
        // --------------------------------------

        check_case(
            "BEQ",
            `OPCODE_BRANCH, 3'b000, 7'b0000000,
            0, 0, 0, 0, `ALU_SUB, 1, 0, `WB_ALU
        );

        check_case(
            "BNE",
            `OPCODE_BRANCH, 3'b001, 7'b0000000,
            0, 0, 0, 0, `ALU_SUB, 1, 0, `WB_ALU
        );

        // --------------------------------------
        // JAL
        // --------------------------------------

        check_case(
            "JAL",
            `OPCODE_JAL, 3'b000, 7'b0000000,
            1, 0, 0, 0, `ALU_ADD, 0, 1, `WB_PC4
        );

        // --------------------------------------
        // Invalid instruction tests
        // --------------------------------------

        check_case(
            "INVALID R-TYPE funct7",
            `OPCODE_R_TYPE, 3'b000, 7'b0000001,
            0, 0, 0, 0, `ALU_ADD, 0, 0, `WB_ALU
        );

        check_case(
            "INVALID R-TYPE funct3",
            `OPCODE_R_TYPE, 3'b001, 7'b0000000,
            0, 0, 0, 0, `ALU_ADD, 0, 0, `WB_ALU
        );

        check_case(
            "INVALID LOAD funct3",
            `OPCODE_LOAD, 3'b000, 7'b0000000,
            0, 0, 0, 0, `ALU_ADD, 0, 0, `WB_ALU
        );

        check_case(
            "INVALID STORE funct3",
            `OPCODE_STORE, 3'b000, 7'b0000000,
            0, 0, 0, 0, `ALU_ADD, 0, 0, `WB_ALU
        );

        check_case(
            "INVALID BRANCH funct3",
            `OPCODE_BRANCH, 3'b010, 7'b0000000,
            0, 0, 0, 0, `ALU_ADD, 0, 0, `WB_ALU
        );

        check_case(
            "UNKNOWN OPCODE",
            7'b1111111, 3'b000, 7'b0000000,
            0, 0, 0, 0, `ALU_ADD, 0, 0, `WB_ALU
        );

        // --------------------------------------
        // Test finished
        // --------------------------------------

        $display("--------------------------------");
        $display("ALL %0d CONTROL UNIT TESTS PASSED!", test_count);
        $display("--------------------------------");

        $finish;

    end

endmodule