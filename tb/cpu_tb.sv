`timescale 1ns/1ps

module cpu_tb;
    logic clk = 0;
    logic rst_n = 0;
    logic [31:0] debug_pc, debug_inst;

    cpu_top #(.IMEM_INIT_FILE("tests/s0_smoke.hex")) dut (
        .clk(clk), .rst_n(rst_n), .debug_pc(debug_pc), .debug_inst(debug_inst)
    );
    always #5 clk = ~clk;
    initial begin
        #2000;
        $fatal(1, "CPU test timed out");
    end

    task automatic step(
        input logic [31:0] expected_pc, expected_inst, expected_next
    );
        if (debug_pc !== expected_pc || debug_inst !== expected_inst)
            $fatal(1, "Fetch PC=%08h inst=%08h, expected PC=%08h inst=%08h",
                   debug_pc, debug_inst, expected_pc, expected_inst);
        @(posedge clk);
        #1;
        if (debug_pc !== expected_next)
            $fatal(1, "PC %08h advanced to %08h, expected %08h",
                   expected_pc, debug_pc, expected_next);
        $display("PC=%08h inst=%08h next=%08h", expected_pc, expected_inst, debug_pc);
    endtask

    task automatic check_reg(input int index, input logic [31:0] expected);
        if (dut.rf.regs[index] !== expected)
            $fatal(1, "x%0d=%08h, expected %08h", index, dut.rf.regs[index], expected);
    endtask

    initial begin
        $dumpfile("results/s0_cpu.vcd");
        $dumpvars(0, cpu_tb);

        dut.dmem.words[0] = 32'hA1B2C3D4;
        dut.dmem.words[1] = 32'h11223344;
        @(posedge clk);
        #1;
        if (debug_pc !== 32'd0)
            $fatal(1, "Synchronous reset failed to clear PC");
        check_reg(1, 32'd0);

        @(posedge clk);
        #1;
        if (dut.mem_write !== 1'b1 || dut.dmem.words[0] !== 32'hA1B2C3D4)
            $fatal(1, "Store at PC 0 was not blocked during reset");

        @(negedge clk);
        rst_n = 1;
        #1;
        step(32'h00000000, 32'h00002023, 32'h00000004); // sw x0,0(x0)
        step(32'h00000004, 32'h00500093, 32'h00000008); // addi x1,x0,5
        step(32'h00000008, 32'h00300113, 32'h0000000c); // addi x2,x0,3
        step(32'h0000000c, 32'h002081b3, 32'h00000010); // add x3,x1,x2
        step(32'h00000010, 32'h40208233, 32'h00000014); // sub x4,x1,x2
        step(32'h00000014, 32'h0020f2b3, 32'h00000018); // and x5,x1,x2
        step(32'h00000018, 32'h0020e333, 32'h0000001c); // or x6,x1,x2
        step(32'h0000001c, 32'h00302223, 32'h00000020); // sw x3,4(x0)
        step(32'h00000020, 32'h00402383, 32'h00000024); // lw x7,4(x0)
        step(32'h00000024, 32'h00338463, 32'h0000002c); // beq x7,x3,+8
        step(32'h0000002c, 32'h00208463, 32'h00000030); // beq x1,x2,+8
        step(32'h00000030, 32'h00209463, 32'h00000038); // bne x1,x2,+8
        step(32'h00000038, 32'h00719463, 32'h0000003c); // bne x3,x7,+8
        step(32'h0000003c, 32'h0080046f, 32'h00000044); // jal x8,+8
        step(32'h00000044, 32'h00700013, 32'h00000048); // addi x0,x0,7
        step(32'h00000048, 32'hffffffff, 32'h0000004c); // illegal
        step(32'h0000004c, 32'h0000006f, 32'h0000004c); // jal x0,0

        check_reg(0, 32'd0);
        check_reg(1, 32'd5);
        check_reg(2, 32'd3);
        check_reg(3, 32'd8);
        check_reg(4, 32'd2);
        check_reg(5, 32'd1);
        check_reg(6, 32'd7);
        check_reg(7, 32'd8);
        check_reg(8, 32'h40);
        check_reg(31, 32'd0);
        if (dut.dmem.words[0] !== 32'd0 || dut.dmem.words[1] !== 32'd8)
            $fatal(1, "DMEM words 0/1=%08h/%08h, expected 00000000/00000008",
                   dut.dmem.words[0], dut.dmem.words[1]);

        $display("PASS S0: 10 instruction types; reset write protection; branches; JAL; x0");
        $display("x1..x8 = 5, 3, 8, 2, 1, 7, 8, 0x40; x0=x31=0; mem[0]=0; mem[4]=8; PC=0x4c");
        $finish;
    end
endmodule
