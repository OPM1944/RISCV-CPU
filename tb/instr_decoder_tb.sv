
`timescale 1ns / 1ps

module instr_decoder_tb;

    // =====================================================
    // 1. Testbench signals
    // =====================================================

    logic [31:0] inst;

    logic [6:0] opcode;
    logic [4:0] rd;
    logic [2:0] funct3;
    logic [4:0] rs1;
    logic [4:0] rs2;
    logic [6:0] funct7;


    // =====================================================
    // 2. Instantiate Decoder
    // =====================================================

    instr_decoder uut (
        .inst(inst),
        .opcode(opcode),
        .rd(rd),
        .funct3(funct3),
        .rs1(rs1),
        .rs2(rs2),
        .funct7(funct7)
    );


    // =====================================================
    // 3. Reusable test task
    // =====================================================

    task automatic check_case(
        input string test_name,
        input logic [31:0] test_inst,
        input logic [6:0] exp_opcode,
        input logic [4:0] exp_rd,
        input logic [2:0] exp_funct3,
        input logic [4:0] exp_rs1,
        input logic [4:0] exp_rs2,
        input logic [6:0] exp_funct7
    );

    begin
        inst = test_inst;

        #10;

        if (
            opcode === exp_opcode &&
            rd     === exp_rd &&
            funct3 === exp_funct3 &&
            rs1    === exp_rs1 &&
            rs2    === exp_rs2 &&
            funct7 === exp_funct7
        ) begin
            $display("PASS: %s", test_name);
        end
        else begin
            $display("FAIL: %s", test_name);

            $display("Expected opcode=%b rd=%b funct3=%b rs1=%b rs2=%b funct7=%b",
                exp_opcode, exp_rd, exp_funct3,
                exp_rs1, exp_rs2, exp_funct7);

            $display("Actual   opcode=%b rd=%b funct3=%b rs1=%b rs2=%b funct7=%b",
                opcode, rd, funct3, rs1, rs2, funct7);

            $fatal(1, "Decoder test failed!");
        end
    end

    endtask


    // =====================================================
    // 4. Test procedure
    // =====================================================

    initial begin

        $dumpfile("results/instr_decoder.vcd");
        $dumpvars(0, instr_decoder_tb);

        // -----------------------------
        // R-type instructions
        // -----------------------------

        check_case(
            "ADD",
            {7'b0000000, 5'd2, 5'd1, 3'b000, 5'd3, 7'b0110011},
            7'b0110011, 5'd3, 3'b000, 5'd1, 5'd2, 7'b0000000
        );

        check_case(
            "SUB",
            {7'b0100000, 5'd12, 5'd11, 3'b000, 5'd10, 7'b0110011},
            7'b0110011, 5'd10, 3'b000, 5'd11, 5'd12, 7'b0100000
        );

        check_case(
            "AND",
            {7'b0000000, 5'd2, 5'd1, 3'b111, 5'd3, 7'b0110011},
            7'b0110011, 5'd3, 3'b111, 5'd1, 5'd2, 7'b0000000
        );

        check_case(
            "OR",
            {7'b0000000, 5'd2, 5'd1, 3'b110, 5'd3, 7'b0110011},
            7'b0110011, 5'd3, 3'b110, 5'd1, 5'd2, 7'b0000000
        );


        // -----------------------------
        // I-type instructions
        // -----------------------------

       
        check_case(
            "ADDI",
            {7'b0001001, 5'd3, 5'd6, 3'b000, 5'd3, 7'b0010011},
            7'b0010011, 5'd3, 3'b000, 5'd6, 5'd3, 7'b0001001
        );


        check_case(
        "LW",
        {7'b0000000, 5'd0, 5'd2, 3'b010, 5'd8, 7'b0000011},
        7'b0000011, 5'd8, 3'b010, 5'd2, 5'd0, 7'b0000000
        );



        // -----------------------------
        // S-type instruction
        // -----------------------------

        check_case(
            "SW",
            {7'b0000000, 5'd9, 5'd4, 3'b010, 5'b01100, 7'b0100011},
            7'b0100011, 5'd12, 3'b010, 5'd4, 5'd9, 7'b0000000
        );


        // ---------------------------
        // B-type instructions
        // -----------------------------

        check_case(
            "BEQ",
            {1'b0, 6'b000000, 5'd2, 5'd1,
             3'b000, 4'b1000, 1'b0, 7'b1100011},
            7'b1100011, 5'd16, 3'b000, 5'd1, 5'd2, 7'b0000000
        );

        check_case(
            "BNE",
            {1'b0, 6'b000000, 5'd2, 5'd1,
             3'b001, 4'b0100, 1'b0, 7'b1100011},
            7'b1100011, 5'd8, 3'b001, 5'd1, 5'd2, 7'b0000000
        );


        // -----------------------------
        // J-type instruction
        // -----------------------------

        check_case(
            "JAL",
            {1'b0, 10'b0000000000, 1'b0, 8'b00000000,
             5'd1, 7'b1101111},
            7'b1101111, 5'd1, 3'b000, 5'd0, 5'd0, 7'b0000000
        );


        // -----------------------------
        // Test finished
        // -----------------------------

        $display("--------------------------------");
        $display("ALL 10 DECODER TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
