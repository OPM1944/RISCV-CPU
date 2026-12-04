
`timescale 1ns/1ps

module branch_unit_tb;

    logic branch;
    logic [2:0] funct3;

    logic [31:0] rs1_data;
    logic [31:0] rs2_data;

    logic branch_taken;

    integer test_count;

    branch_unit dut (
        .branch(branch),
        .funct3(funct3),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .branch_taken(branch_taken)
    );

    task automatic check_case(
        input string name,
        input logic en,
        input logic [2:0] f3,
        input logic [31:0] a,
        input logic [31:0] b,
        input logic expected
    );

        begin
            branch = en;
            funct3 = f3;
            rs1_data = a;
            rs2_data = b;

            #10;

            if (branch_taken !== expected) begin
                $display("FAIL: %s", name);
                $display("Expected=%b Actual=%b",
                         expected, branch_taken);
                $fatal(1, "Branch Unit test failed!");
            end
            else begin
                test_count = test_count + 1;
                $display("PASS: %s", name);
            end
        end

    endtask

    initial begin

        test_count = 0;

        // Generate waveform
        $dumpfile("results/branch_unit.vcd");
        $dumpvars(0, branch_unit_tb);

        $display("BRANCH UNIT TEST START");

        // BEQ
        check_case("BEQ equal",
                   1, 3'b000, 32'd10, 32'd10, 1);

        check_case("BEQ not equal",
                   1, 3'b000, 32'd10, 32'd20, 0);

        // BNE
        check_case("BNE not equal",
                   1, 3'b001, 32'd10, 32'd20, 1);

        check_case("BNE equal",
                   1, 3'b001, 32'd10, 32'd10, 0);

        // Branch disabled
        check_case("Branch disabled",
                   0, 3'b000, 32'd10, 32'd10, 0);

        // Invalid funct3
        check_case("Invalid funct3",
                   1, 3'b010, 32'd10, 32'd20, 0);

        $display("-----------------------------");
        $display("ALL %0d BRANCH TESTS PASSED!",
                 test_count);
        $display("-----------------------------");

        $finish;

    end

endmodule
