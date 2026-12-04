`ifndef RISCV_DEFS_VH
`define RISCV_DEFS_VH

// S1 interface draft. Replace the shared header only after both sides agree.
`define OPCODE_LOAD    7'b0000011
`define OPCODE_I_TYPE  7'b0010011
`define OPCODE_STORE   7'b0100011
`define OPCODE_BRANCH  7'b1100011
`define OPCODE_JAL     7'b1101111
`define OPCODE_R_TYPE  7'b0110011
`define OPCODE_LUI     7'b0110111
`define OPCODE_AUIPC   7'b0010111
`define OPCODE_JALR    7'b1100111

`define ALU_ADD  4'b0000
`define ALU_SUB  4'b0001
`define ALU_AND  4'b0010
`define ALU_OR   4'b0011
`define ALU_XOR  4'b0100
`define ALU_SLT  4'b0101
`define ALU_SLTU 4'b0110
`define ALU_SLL  4'b0111
`define ALU_SRL  4'b1000
`define ALU_SRA  4'b1001

`define ALU_A_RS1  2'b00
`define ALU_A_ZERO 2'b01
`define ALU_A_PC   2'b10

`define WB_ALU  2'b00
`define WB_MEM  2'b01
`define WB_PC4  2'b10

`endif
