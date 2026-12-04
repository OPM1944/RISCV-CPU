# RISC-V CPU Module Interface Specification

版本：V1.0

当前阶段：S0 单周期 CPU

状态：接口冻结版

---

## 1. Global Configuration

| 项目 | 统一规定 |
|---|---|
| CPU 架构 | RISC-V RV32I 子集 |
| CPU 数据位宽 | 32 bit |
| 指令位宽 | 32 bit |
| 通用寄存器数量 | 32 |
| 寄存器地址位宽 | 5 bit |
| 时钟信号 | clk |
| 复位信号 | rst_n |
| 复位方式 | 低电平有效 |
| 硬件描述语言 | SystemVerilog 2012 |
| 仿真工具 | Icarus Verilog |
| 波形查看工具 | GTKWave |
| FPGA 综合工具 | Vivado |

### 1.1 S0 支持的指令

| 指令类型 | 指令 |
|---|---|
| R-type | ADD、SUB、AND、OR |
| I-type | ADDI |
| Load | LW |
| Store | SW |
| B-type | BEQ、BNE |
| J-type | JAL |

共支持 10 条指令。

### 1.2 全局设计约定

1. 所有数据通路统一使用 32 位。
2. 指令长度固定为 32 位。
3. 所有模块接口必须遵守本文件。
4. 所有公共 Opcode 和控制编码统一定义在 `riscv_defs.vh`。
5. 组合逻辑模块使用 `always_comb` 或连续赋值。
6. 时序逻辑使用 `always_ff`。
7. 所有组合逻辑必须为输出提供完整赋值，避免锁存器。
8. 所有模块必须能够独立编译和验证。

---

## 2. Module Assignment

### 2.1 张昊朗负责

| 模块 | 文件名 | 功能 |
|---|---|---|
| 指令译码 | instr_decoder.sv | 提取指令字段 |
| 立即数生成 | imm_gen.sv | 提取、拼接和扩展立即数 |
| 控制器 | control_unit.sv | 产生 CPU 控制信号 |
| 分支控制 | branch_unit.sv | 判断条件分支是否成立 |
| 顶层模块 | cpu_top.sv | 连接所有 CPU 模块 |
| 测试平台 | cpu_tb.sv | 验证 CPU 整体功能 |

### 2.2 赖心然负责

| 模块 | 文件名 | 功能 |
|---|---|---|
| 程序计数器 | pc_reg.sv | 保存当前 PC |
| 指令存储器 | inst_mem.sv | 存储和读取指令 |
| 寄存器堆 | reg_file.sv | 保存 32 个通用寄存器 |
| 算术逻辑单元 | alu.sv | 执行算术和逻辑运算 |
| 数据存储器 | data_mem.sv | 读取和写入数据 |
| 多路选择器 | mux2.sv | 选择不同数据输入 |

---

## 3. Module Interfaces

### 3.1 PC Register

文件：`rtl/single_cycle/pc_reg.sv`

功能：

保存当前正在执行的指令地址，并根据下一 PC 地址更新程序计数器。

Inputs:

- `clk`: 时钟信号。
- `rst_n`: 低电平有效复位。
- `pc_next[31:0]`: 下一条指令地址。

Outputs:

- `pc_current[31:0]`: 当前指令地址。

设计要求：

1. 在时钟上升沿更新 PC。
2. 复位时 PC 清零。
3. 正常情况下，PC 由顶层提供的 `pc_next` 更新。
4. 默认顺序执行时，下一 PC 为 PC + 4。

### 3.2 Instruction Memory

文件：`rtl/single_cycle/inst_mem.sv`

功能：

根据 PC 地址读取对应的 32 位指令。

Inputs:

- `addr[31:0]`: 指令地址。

Outputs:

- `inst[31:0]`: 读取的指令。

设计要求：

1. 采用组合逻辑读取。
2. 指令按 4 字节排列。
3. 地址采用字节寻址。
4. 初始阶段使用仿真指令数组。
5. 支持通过 `$readmemh` 初始化指令存储器。
6. 指令存储器与数据存储器相互独立。

### 3.3 Register File

文件：`rtl/single_cycle/reg_file.sv`

功能：

存储 CPU 的 32 个通用寄存器，为 ALU 提供两个源操作数，并接收执行结果。

Inputs:

- `clk`: 时钟。
- `rst_n`: 低电平有效复位。
- `we`: 寄存器写使能。
- `rs1_addr[4:0]`: 第一源寄存器地址。
- `rs2_addr[4:0]`: 第二源寄存器地址。
- `rd_addr[4:0]`: 目的寄存器地址。
- `rd_data[31:0]`: 写回数据。

Outputs:

- `rs1_data[31:0]`: 第一源寄存器数据。
- `rs2_data[31:0]`: 第二源寄存器数据。

设计要求：

1. 包含 32 个 32 位通用寄存器。
2. 支持两个组合读端口。
3. 支持一个时钟上升沿写端口。
4. x0 恒为 0，不允许写入。
5. 复位时寄存器初始化为 0。
6. 写使能有效且 `rd_addr != 0` 时，才允许写入。

### 3.4 Instruction Decoder

文件：`rtl/single_cycle/instr_decoder.sv`

功能：

提取 32 位 RISC-V 指令中的各个字段。

Inputs:

- `inst[31:0]`: 当前指令。

Outputs:

- `opcode[6:0]`: 操作码。
- `rd[4:0]`: 目的寄存器地址。
- `funct3[2:0]`: 功能字段。
- `rs1[4:0]`: 第一源寄存器地址。
- `rs2[4:0]`: 第二源寄存器地址。
- `funct7[6:0]`: 功能字段。

设计要求：

1. 使用组合逻辑。
2. 直接从指令中提取字段。
3. 不负责立即数生成。
4. 不负责控制信号生成。

### 3.5 Immediate Generator

文件：`rtl/single_cycle/imm_gen.sv`

功能：

根据指令格式提取立即数字段，重新组合并进行符号扩展。

Inputs:

- `inst[31:0]`: 当前指令。

Outputs:

- `imm[31:0]`: 生成的 32 位立即数。

设计要求：

1. 支持 I 型立即数。
2. 支持 S 型立即数。
3. 支持 B 型立即数。
4. 支持 J 型立即数。
5. 根据最高符号位进行符号扩展。
6. 不负责指令译码和控制信号生成。

### 3.6 ALU

文件：`rtl/single_cycle/alu.sv`

功能：

执行 CPU 所需的算术和逻辑运算。

Inputs:

- `a[31:0]`: 操作数 A。
- `b[31:0]`: 操作数 B。
- `alu_ctrl[3:0]`: ALU 操作控制。

Outputs:

- `result[31:0]`: 运算结果。
- `zero`: 运算结果是否为零。

S0 支持：

| 操作 | 功能 |
|---|---|
| ADD | a + b |
| SUB | a - b |
| AND | a & b |
| OR | a \| b |

设计要求：

1. 使用组合逻辑。
2. 所有运算结果为 32 位。
3. `zero` 在 `result == 0` 时置 1。
4. 不负责寄存器写回。
5. 不负责 PC 更新。

### 3.7 Data Memory

文件：`rtl/single_cycle/data_mem.sv`

功能：

保存 CPU 执行 LW、SW 指令所需的数据。

Inputs:

- `clk`: 时钟。
- `mem_read`: 存储器读使能。
- `mem_write`: 存储器写使能。
- `addr[31:0]`: 访问地址。
- `write_data[31:0]`: 写入数据。

Outputs:

- `read_data[31:0]`: 读取的数据。

设计要求：

1. S0 仅支持 LW 和 SW。
2. 采用组合逻辑读取。
3. 写操作在时钟上升沿完成。
4. 地址采用字节寻址。
5. S0 以 32 位字为存储单元。
6. LW、SW 按 4 字节自然对齐地址访问。
7. 使用 `addr[31:2]` 选择对应的 32 位存储单元。
8. 读使能无效时，输出 0。
9. 初始阶段通过仿真数组保存数据。

### 3.8 Control Unit

文件：`rtl/single_cycle/control_unit.sv`

功能：

根据指令的 Opcode、funct3 和 funct7 生成 CPU 控制信号。

Inputs:

- `opcode[6:0]`: 操作码。
- `funct3[2:0]`: 功能字段。
- `funct7[6:0]`: 功能字段。

Outputs:

- `reg_write`: 寄存器写使能。
- `mem_read`: 数据存储器读使能。
- `mem_write`: 数据存储器写使能。
- `alu_src`: ALU 第二操作数选择。
- `branch`: 条件分支指令标志。
- `jump`: 无条件跳转指令标志。
- `alu_ctrl[3:0]`: ALU 操作控制。
- `wb_sel[1:0]`: 写回数据选择。

设计要求：

1. 根据 Opcode 判断指令类型。
2. 根据 funct3、funct7 判断具体操作。
3. 为不同指令生成对应的控制信号。
4. 不支持的指令必须输出安全默认值。
5. 不直接计算分支目标地址。
6. 不直接控制 PC 寄存器。

写回选择编码：

| wb_sel | 写回数据来源 |
|---|---|
| 2'b00 | ALU 运算结果 |
| 2'b01 | Data Memory 读取结果 |
| 2'b10 | PC + 4 |
| 2'b11 | 保留 |

### 3.9 Branch Unit

文件：`rtl/single_cycle/branch_unit.sv`

功能：

根据分支指令类型和两个寄存器的数据，判断条件分支是否成立。

Inputs:

- `branch`: 条件分支使能。
- `funct3[2:0]`: 分支功能字段。
- `rs1_data[31:0]`: 第一源寄存器数据。
- `rs2_data[31:0]`: 第二源寄存器数据。

Outputs:

- `branch_taken`: 条件分支是否成立。

S0 支持：

| 指令 | 条件 |
|---|---|
| BEQ | rs1_data == rs2_data |
| BNE | rs1_data != rs2_data |

设计要求：

1. 使用组合逻辑。
2. 当 `branch=0` 时，`branch_taken=0`。
3. 当 `branch=1` 时，根据 funct3 判断分支条件。
4. 不负责生成分支目标地址。
5. 不负责更新 PC。
6. JAL 不通过 Branch Unit 判断。

### 3.10 MUX

文件：`rtl/single_cycle/mux2.sv`

功能：

实现通用二选一多路选择器。

Parameter:

- `WIDTH`: 数据位宽，默认 32。

Inputs:

- `a[WIDTH-1:0]`: 输入 A。
- `b[WIDTH-1:0]`: 输入 B。
- `sel`: 选择信号。

Output:

- `y[WIDTH-1:0]`: 输出数据。

选择规则：

| sel | 输出 |
|---|---|
| 0 | a |
| 1 | b |

设计要求：

1. 使用组合逻辑。
2. 不包含时钟。
3. 不包含复位。
4. S0 主要用于 ALU 第二操作数选择。

三路写回选择由顶层模块使用 `wb_sel[1:0]` 实现，不要求通过两个独立 mux2 模块拼接。

---

## 4. Top-Level Interface

文件：`rtl/single_cycle/cpu_top.sv`

模块名称：

`cpu_top`

功能：

连接 CPU 内部所有硬件模块，形成完整的单周期 RISC-V CPU。

Inputs:

- `clk`: 时钟。
- `rst_n`: 低电平有效复位。

Outputs:

- `debug_pc[31:0]`: 当前 PC。
- `debug_inst[31:0]`: 当前指令。

设计要求：

1. 连接 PC、指令存储器、寄存器堆。
2. 连接指令译码器、立即数生成器和控制单元。
3. 连接 ALU、数据存储器和分支控制单元。
4. 实现 ALU 操作数选择。
5. 实现三路寄存器写回选择。
6. 实现 PC+4 计算。
7. 实现分支目标地址计算。
8. 实现 JAL 跳转目标地址计算。
9. 根据分支和跳转条件选择下一 PC。
10. 所有内部模块必须按照本文件规定的接口连接。

---

## 5. Control Signal Definitions

### 5.1 ALU Control

| alu_ctrl | 操作 |
|---|---|
| 0000 | ADD |
| 0001 | SUB |
| 0010 | AND |
| 0011 | OR |

### 5.2 Writeback Selection

| wb_sel | 来源 |
|---|---|
| 00 | ALU |
| 01 | Data Memory |
| 10 | PC + 4 |
| 11 | 保留 |

### 5.3 ALU Source Selection

| alu_src | ALU 第二操作数 |
|---|---|
| 0 | rs2_data |
| 1 | imm |

---

## 6. Instruction Control Table

| 指令 | reg_write | mem_read | mem_write | alu_src | branch | jump | wb_sel | alu_ctrl |
|---|---|---|---|---|---|---|---|---|
| ADD | 1 | 0 | 0 | 0 | 0 | 0 | 00 | 0000 |
| SUB | 1 | 0 | 0 | 0 | 0 | 0 | 00 | 0001 |
| AND | 1 | 0 | 0 | 0 | 0 | 0 | 00 | 0010 |
| OR | 1 | 0 | 0 | 0 | 0 | 0 | 00 | 0011 |
| ADDI | 1 | 0 | 0 | 1 | 0 | 0 | 00 | 0000 |
| LW | 1 | 1 | 0 | 1 | 0 | 0 | 01 | 0000 |
| SW | 0 | 0 | 1 | 1 | 0 | 0 | 00 | 0000 |
| BEQ | 0 | 0 | 0 | 0 | 1 | 0 | 00 | 0001 |
| BNE | 0 | 0 | 0 | 0 | 1 | 0 | 00 | 0001 |
| JAL | 1 | 0 | 0 | 0 | 0 | 1 | 10 | 0000 |

说明：

1. BEQ、BNE 使用两个寄存器数据进行比较。
2. SW 不允许写回通用寄存器。
3. LW 将 Data Memory 数据写回寄存器。
4. JAL 将 PC+4 写回 rd。
5. JAL 的跳转目标地址由 PC+imm 计算。

---

## 7. Development Rules

1. 所有模块必须遵守本文件约定的端口名称和位宽。
2. 模块之间不得随意修改接口。
3. 修改接口前必须通知所有相关负责人。
4. 接口修改后，必须同步修改 RTL、Testbench 和相关设计文档。
5. 所有模块统一使用 32 位数据通路。
6. 单周期 CPU 的指令执行在一个时钟周期内完成。
7. 所有组合逻辑必须避免锁存器。
8. 所有模块完成后必须进行独立仿真验证。
9. 顶层集成前必须确认所有模块接口一致。
10. `riscv_defs.vh` 是公共操作码和控制编码的唯一依据。
11. 本文档是 S0 单周期 CPU 模块接口的唯一依据。
12. 后续扩展指令时，必须同步更新接口文档和控制编码表。

---

## 8. Version History

| 版本 | 修改内容 |
|---|---|
| V1.0 | 建立 S0 单周期 CPU 统一模块接口 |
| V1.0-Final | 统一三路写回、存储器控制和分支比较接口 |

