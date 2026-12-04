
`ifndef RISCV_DEFS_VH
`define RISCV_DEFS_VH

// ==========================================
// RISC-V RV32I Opcode
// ==========================================

`define OPCODE_LOAD    7'b0000011
`define OPCODE_I_TYPE  7'b0010011
`define OPCODE_STORE   7'b0100011
`define OPCODE_BRANCH  7'b1100011
`define OPCODE_JAL     7'b1101111
`define OPCODE_R_TYPE  7'b0110011

// ==========================================
// ALU Control
// ==========================================

`define ALU_ADD 4'b0000
`define ALU_SUB 4'b0001
`define ALU_AND 4'b0010
`define ALU_OR  4'b0011

// ==========================================
// Writeback Selection
// ==========================================

`define WB_ALU  2'b00
`define WB_MEM  2'b01
`define WB_PC4  2'b10

`endif
