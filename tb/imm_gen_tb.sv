
`timescale 1ns / 1ps

module imm_gen_tb;

    // =========================================
    // 1. Testbench signals
    // =========================================

    logic [31:0] inst;
    logic [31:0] imm;


    // =========================================
    // 2. Instantiate imm_gen
    // =========================================

    imm_gen uut (
        .inst(inst),
        .imm(imm)
    );


    // =========================================
    // 3. Reusable test task
    // =========================================

    task automatic check_case(
        input string test_name,
        input logic [31:0] test_inst,
        input logic [31:0] expected_imm
    );

    begin

        inst = test_inst;

        #10;

        if (imm === expected_imm) begin

            $display("PASS: %s | imm = %h",
                     test_name, imm);

        end
        else begin

            $display("FAIL: %s", test_name);

            $display("Expected: %h", expected_imm);
            $display("Actual:   %h", imm);

            $fatal(1, "Immediate generation test failed!");

        end

    end

    endtask


    // =========================================
    // 4. Test procedure
    // =========================================

    initial begin

        $dumpfile("results/imm_gen.vcd");
        $dumpvars(0, imm_gen_tb);


        // -------------------------------------
        // I-type tests
        // -------------------------------------

        // ADDI: +10
        check_case(
            "I_TYPE_POSITIVE",
            {7'b0000000, 5'b01010,
             5'd1, 3'b000, 5'd3, 7'b0010011},
            32'd10
        );

        // ADDI: -2
        check_case(
            "I_TYPE_NEGATIVE",
            {7'b1111111, 5'b11110,
             5'd1, 3'b000, 5'd3, 7'b0010011},
            -32'sd2
        );

        // LW: +12
        check_case(
            "LW_POSITIVE",
            {7'b0000000, 5'b01100,
             5'd2, 3'b010, 5'd8, 7'b0000011},
            32'd12
        );


        // -------------------------------------
        // S-type tests
        // -------------------------------------

        // SW: +12
        check_case(
            "S_TYPE_POSITIVE",
            {7'b0000000, 5'd5, 5'd2,
             3'b010, 5'b01100, 7'b0100011},
            32'd12
        );

        // SW: -4
        check_case(
            "S_TYPE_NEGATIVE",
            {7'b1111111, 5'd5, 5'd2,
             3'b010, 5'b11100, 7'b0100011},
            -32'sd4
        );


        // -------------------------------------
        // B-type tests
        // -------------------------------------

        // BEQ: +12
        check_case(
            "B_TYPE_POSITIVE",
            {1'b0, 6'b000000, 5'd2, 5'd1,
             3'b000, 4'b0110, 1'b0, 7'b1100011},
            32'd12
        );

        // BEQ: -4
        check_case(
            "B_TYPE_NEGATIVE",
            {1'b1, 6'b111111, 5'd2, 5'd1,
             3'b000, 4'b1110, 1'b1, 7'b1100011},
            -32'sd4
        );


        // -------------------------------------
        // J-type tests
        // -------------------------------------

        // JAL: +100
        check_case(
            "J_TYPE_POSITIVE",
            {1'b0, 10'b0000110010, 1'b0,
             8'b00000000, 5'd1, 7'b1101111},
            32'd100
        );

        // JAL: -4
        check_case(
            "J_TYPE_NEGATIVE",
            {1'b1, 10'b1111111110, 1'b1,
             8'b11111111, 5'd1, 7'b1101111},
            -32'sd4
        );


        // -------------------------------------
        // Unsupported instruction
        // -------------------------------------

        check_case(
            "UNSUPPORTED",
            {7'b0000000, 5'd2, 5'd1,
             3'b000, 5'd3, 7'b0110011},
            32'd0
        );


        // -------------------------------------
        // Test finished
        // -------------------------------------

        $display("--------------------------------");
        $display("ALL 10 IMM_GEN TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
