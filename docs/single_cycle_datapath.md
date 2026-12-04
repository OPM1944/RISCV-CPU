# RISC-V CPU Single-Cycle Datapath Design

版本：V1.0

当前阶段：S0 单周期 CPU

状态：架构设计冻结版

---

# 1. Project Overview

## 1.1 项目目标

本项目旨在设计并实现一个基于 RISC-V RV32I 指令集子集的 32 位单周期处理器。

处理器采用模块化设计，将 CPU 划分为指令译码、立即数生成、控制信号生成、数据通路、存储器访问和 PC 更新等功能模块。

每条指令在一个时钟周期内完成执行。

## 1.2 S0 支持的指令

| 指令类型 | 指令 |
|---|---|
| R-type | ADD、SUB、AND、OR |
| I-type | ADDI |
| Load | LW |
| Store | SW |
| B-type | BEQ、BNE |
| J-type | JAL |

共支持 10 条指令。

## 1.3 设计原则

1. 所有模块独立实现、独立验证。
2. 模块之间通过统一接口连接。
3. 所有数据通路采用 32 位。
4. 组合逻辑负责数据计算和选择。
5. 时序逻辑负责 PC、寄存器堆和数据存储器状态更新。
6. 先完成单周期 CPU，再扩展五级流水线。
7. 单周期和流水线版本复用经过验证的基础功能模块。

---

# 2. Overall Architecture

## 2.1 CPU 整体结构

CPU 的主要组成模块如下：

1. PC Register：程序计数器。
2. Instruction Memory：指令存储器。
3. Instruction Decoder：指令译码器。
4. Immediate Generator：立即数生成器。
5. Control Unit：控制单元。
6. Register File：寄存器堆。
7. ALU：算术逻辑单元。
8. Data Memory：数据存储器。
9. Branch Unit：分支控制单元。
10. MUX：多路选择器。
11. CPU Top：顶层连接模块。

## 2.2 整体数据流

CPU 的基本数据流如下：

PC Register
    |
    v
Instruction Memory
    |
    v
Instruction Decoder
    |
    +--------------------------+
    |                          |
    v                          v
Immediate Generator       Control Unit
    |                          |
    |                          v
    |                     Control Signals
    |                          |
    v                          v
Register File <----------- Control Unit
    |
    +--------------------------+
    |                          |
    v                          v
  ALU Input A              ALU Input B MUX
                               ^
                               |
                          Immediate
    |                          |
    +------------+-------------+
                 |
                 v
                ALU
                 |
          +------+------+
          |             |
          v             v
      Data Memory   Writeback MUX
          |             ^
          |             |
          +-------------+
                        |
                        v
                   Register File

PC + 4 / Branch Target / Jump Target
                        |
                        v
                    PC MUX
                        |
                        v
                    PC Register

说明：

1. Decoder 提取指令字段。
2. Immediate Generator 生成立即数。
3. Control Unit 生成控制信号。
4. Register File 提供源寄存器数据。
5. ALU 完成运算或地址计算。
6. Data Memory 完成数据读取和写入。
7. Writeback MUX 选择寄存器写回数据。
8. PC MUX 选择下一条指令地址。

---

# 3. Instruction Fetch Stage

## 3.1 功能

取指阶段负责根据当前 PC 地址，从指令存储器中读取一条 32 位指令。

## 3.2 涉及模块

- pc_reg.sv
- inst_mem.sv

## 3.3 数据流

PC Register 输出：

pc_current[31:0]

将当前 PC 连接到 Instruction Memory：

inst = InstructionMemory[pc_current]

Instruction Memory 输出：

inst[31:0]

同时，顶层计算：

pc_plus4 = pc_current + 4

用于默认顺序执行。

## 3.4 PC 更新

默认情况下：

PC_next = PC_current + 4

如果发生条件分支或无条件跳转，则根据控制信号选择目标地址。

PC 在时钟上升沿更新。

## 3.5 设计要求

1. PC 为 32 位寄存器。
2. 复位时 PC 清零。
3. 指令存储器采用组合读取。
4. 指令长度固定为 4 字节。
5. 正常顺序执行时 PC 每次增加 4。

---

# 4. Instruction Decode Stage

## 4.1 功能

译码阶段负责提取指令中的各个字段，并确定当前指令的操作类型。

## 4.2 涉及模块

- instr_decoder.sv
- imm_gen.sv
- control_unit.sv

## 4.3 指令字段提取

输入：

inst[31:0]

输出：

| 字段 | 位范围 | 位宽 |
|---|---|---|
| opcode | inst[6:0] | 7 |
| rd | inst[11:7] | 5 |
| funct3 | inst[14:12] | 3 |
| rs1 | inst[19:15] | 5 |
| rs2 | inst[24:20] | 5 |
| funct7 | inst[31:25] | 7 |

Decoder 只负责提取字段，不负责执行指令。

## 4.4 立即数生成

Immediate Generator 根据指令格式生成 32 位立即数。

S0 支持：

| 指令格式 | 指令 |
|---|---|
| I-type | ADDI、LW |
| S-type | SW |
| B-type | BEQ、BNE |
| J-type | JAL |

输出：

imm[31:0]

立即数生成后供 ALU 或 PC 地址计算使用。

## 4.5 控制信号生成

Control Unit 根据：

- opcode
- funct3
- funct7

产生以下控制信号：

| 信号 | 功能 |
|---|---|
| reg_write | 寄存器写使能 |
| mem_read | 数据存储器读使能 |
| mem_write | 数据存储器写使能 |
| alu_src | ALU 第二操作数选择 |
| branch | 条件分支标志 |
| jump | 无条件跳转标志 |
| alu_ctrl | ALU 操作控制 |
| wb_sel | 写回数据选择 |

---

# 5. Register Read Stage

## 5.1 功能

从寄存器堆读取当前指令所需的源操作数。

## 5.2 涉及模块

- reg_file.sv

## 5.3 数据流

Decoder 输出：

- rs1
- rs2
- rd

Register File 接收：

rs1_addr = rs1

rs2_addr = rs2

并输出：

- rs1_data[31:0]
- rs2_data[31:0]

其中：

rs1_data 为第一操作数。

rs2_data 为第二操作数。

## 5.4 寄存器堆要求

1. 包含 32 个 32 位通用寄存器。
2. 支持两个组合读端口。
3. 支持一个时钟上升沿写端口。
4. x0 恒为 0。
5. 写入 x0 的操作必须被忽略。

## 5.5 不同指令的寄存器读取

| 指令 | 使用的寄存器 |
|---|---|
| ADD | rs1、rs2 |
| SUB | rs1、rs2 |
| AND | rs1、rs2 |
| OR | rs1、rs2 |
| ADDI | rs1 |
| LW | rs1 |
| SW | rs1、rs2 |
| BEQ | rs1、rs2 |
| BNE | rs1、rs2 |
| JAL | 不需要源寄存器 |

---

# 6. Execute Stage

## 6.1 功能

执行阶段负责完成算术运算、逻辑运算、内存地址计算以及分支条件判断。

## 6.2 涉及模块

- alu.sv
- mux2.sv
- branch_unit.sv

## 6.3 ALU 操作数选择

ALU 有两个输入：

A = rs1_data

B 根据 alu_src 选择：

当 alu_src = 0：

B = rs2_data

当 alu_src = 1：

B = imm

因此：

ALU_A = rs1_data

ALU_B = alu_src ? imm : rs2_data

其中第二个操作数通过 mux2.sv 实现选择。

## 6.4 ALU 运算

S0 支持四种运算：

| alu_ctrl | 运算 | 功能 |
|---|---|---|
| 0000 | ADD | a + b |
| 0001 | SUB | a - b |
| 0010 | AND | a & b |
| 0011 | OR | a \| b |

ALU 输出：

- result[31:0]
- zero

其中：

zero = 1 表示 ALU 运算结果为零。

## 6.5 不同指令的 ALU 操作

| 指令 | ALU 输入 A | ALU 输入 B | 运算 |
|---|---|---|---|
| ADD | rs1_data | rs2_data | ADD |
| SUB | rs1_data | rs2_data | SUB |
| AND | rs1_data | rs2_data | AND |
| OR | rs1_data | rs2_data | OR |
| ADDI | rs1_data | imm | ADD |
| LW | rs1_data | imm | ADD |
| SW | rs1_data | imm | ADD |
| BEQ | rs1_data | rs2_data | SUB |
| BNE | rs1_data | rs2_data | SUB |
| JAL | 不需要 ALU 运算 | | |

说明：

1. LW 和 SW 使用 ALU 计算有效地址。
2. ADDI 使用 ALU 完成寄存器与立即数相加。
3. BEQ 和 BNE 使用寄存器数据进行比较。
4. JAL 的目标地址由顶层计算 PC + imm。

## 6.6 Branch Unit

Branch Unit 根据：

- branch
- funct3
- rs1_data
- rs2_data

判断条件分支是否成立。

支持：

| 指令 | 判断条件 |
|---|---|
| BEQ | rs1_data == rs2_data |
| BNE | rs1_data != rs2_data |

输出：

branch_taken

当条件成立时：

branch_taken = 1

否则：

branch_taken = 0

Branch Unit 不负责计算跳转地址，也不负责直接更新 PC。

---

# 7. Memory Access Stage

## 7.1 功能

访存阶段负责根据 ALU 计算出的地址读取或写入数据存储器。

## 7.2 涉及模块

- data_mem.sv

## 7.3 LW 指令

例如：

LW x5, 12(x2)

执行过程：

1. 从寄存器堆读取 x2。
2. 从立即数生成器获得 12。
3. ALU 计算有效地址。

effective_address = rs1_data + imm

4. Data Memory 根据地址读取数据。
5. 读取结果送往写回选择器。
6. 将读取的数据写入 x5。

## 7.4 SW 指令

例如：

SW x5, 12(x2)

执行过程：

1. 从寄存器堆读取 x2。
2. 从寄存器堆读取 x5。
3. 立即数生成器产生偏移量 12。
4. ALU 计算有效地址。

effective_address = rs1_data + imm

5. Data Memory 接收有效地址。
6. 将 rs2_data 写入对应的存储单元。

## 7.5 存储器设计约定

S0 阶段：

1. 仅支持 LW 和 SW。
2. 使用 32 位数据存储单元。
3. 地址采用字节寻址。
4. 使用 addr[31:2] 选择 32 位存储单元。
5. LW、SW 按 4 字节自然对齐地址访问。
6. 读取采用组合逻辑。
7. 写入在时钟上升沿完成。
8. Instruction Memory 和 Data Memory 分离。

---

# 8. Writeback Stage

## 8.1 功能

写回阶段负责选择正确的数据，并将结果写入目的寄存器 rd。

## 8.2 涉及模块

- Register File
- 顶层 Writeback MUX

## 8.3 三路写回结构

S0 采用三路写回设计。

数据来源：

1. ALU 运算结果。
2. Data Memory 读取结果。
3. PC + 4。

选择信号：

wb_sel[1:0]

选择规则：

| wb_sel | 写回数据 |
|---|---|
| 00 | ALU result |
| 01 | Data Memory read_data |
| 10 | PC + 4 |
| 11 | 保留 |

写回数据：

write_data = selected_writeback_data

随后：

Register File 接收：

- reg_write
- rd
- write_data

在时钟上升沿完成写回。

## 8.4 不同指令的写回来源

| 指令 | 写回数据 |
|---|---|
| ADD | ALU result |
| SUB | ALU result |
| AND | ALU result |
| OR | ALU result |
| ADDI | ALU result |
| LW | Data Memory read_data |
| SW | 不写回 |
| BEQ | 不写回 |
| BNE | 不写回 |
| JAL | PC + 4 |

## 8.5 JAL 的特殊处理

例如：

JAL x1, offset

JAL 执行时需要完成两件事：

第一，更新 PC：

PC_next = PC + imm

第二，将返回地址写入寄存器：

x1 = PC + 4

因此 JAL 使用：

wb_sel = 2'b10

reg_write = 1'b1

---

# 9. PC Update and Branch Control

## 9.1 功能

根据当前指令类型和分支判断结果，选择下一条指令地址。

## 9.2 涉及模块

- pc_reg.sv
- branch_unit.sv
- Immediate Generator
- 顶层 PC MUX

## 9.3 PC 地址计算

顺序执行地址：

pc_plus4 = pc_current + 4

条件分支目标地址：

branch_target = pc_current + imm

JAL 目标地址：

jump_target = pc_current + imm

## 9.4 PC 选择规则

优先级：

1. JAL 跳转。
2. 条件分支成立。
3. 默认顺序执行。

选择逻辑：

if (jump)
    pc_next = jump_target;

else if (branch_taken)
    pc_next = branch_target;

else
    pc_next = pc_plus4;

然后将 pc_next 连接到 PC Register。

在下一个时钟上升沿更新 PC。

## 9.5 PC 更新真值表

| 指令情况 | jump | branch_taken | pc_next |
|---|---:|---:|---|
| 普通指令 | 0 | 0 | PC + 4 |
| BEQ 不成立 | 0 | 0 | PC + 4 |
| BEQ 成立 | 0 | 1 | PC + imm |
| BNE 不成立 | 0 | 0 | PC + 4 |
| BNE 成立 | 0 | 1 | PC + imm |
| JAL | 1 | 0 | PC + imm |

---

# 10. Complete Instruction Execution Flow

本节总结 S0 中 10 条指令的完整执行过程。

## 10.1 R-type 指令

包括：

- ADD
- SUB
- AND
- OR

执行过程：

1. PC 读取当前指令。
2. Instruction Memory 输出指令。
3. Decoder 提取 opcode、rd、rs1、rs2、funct3、funct7。
4. Control Unit 产生控制信号。
5. Register File 读取 rs1 和 rs2。
6. ALU 根据 alu_ctrl 执行对应运算。
7. Writeback MUX 选择 ALU 结果。
8. 将结果写入 rd。
9. PC 更新为 PC + 4。

## 10.2 ADDI

执行过程：

1. 读取指令。
2. Decoder 提取字段。
3. Immediate Generator 生成 I 型立即数。
4. Register File 读取 rs1。
5. ALU 第二操作数选择立即数。
6. ALU 执行加法。
7. 结果写回 rd。
8. PC 更新为 PC + 4。

## 10.3 LW

执行过程：

1. 读取指令。
2. 提取指令字段。
3. 生成 I 型立即数。
4. 读取 rs1。
5. ALU 计算有效地址。
6. Data Memory 读取数据。
7. Writeback MUX 选择存储器数据。
8. 写入 rd。
9. PC 更新为 PC + 4。

## 10.4 SW

执行过程：

1. 读取指令。
2. 提取指令字段。
3. 生成 S 型立即数。
4. 读取 rs1 和 rs2。
5. ALU 计算有效地址。
6. Data Memory 在时钟上升沿完成写入。
7. 不执行寄存器写回。
8. PC 更新为 PC + 4。

## 10.5 BEQ

执行过程：

1. 读取指令。
2. 提取指令字段。
3. 生成 B 型立即数。
4. 读取 rs1 和 rs2。
5. Branch Unit 判断两个寄存器是否相等。
6. 如果相等，PC 更新为 PC + imm。
7. 如果不相等，PC 更新为 PC + 4。
8. 不执行寄存器写回。

## 10.6 BNE

执行过程：

1. 读取指令。
2. 提取指令字段。
3. 生成 B 型立即数。
4. 读取 rs1 和 rs2。
5. Branch Unit 判断两个寄存器是否不相等。
6. 如果不相等，PC 更新为 PC + imm。
7. 如果相等，PC 更新为 PC + 4。
8. 不执行寄存器写回。

## 10.7 JAL

执行过程：

1. 读取指令。
2. 提取指令字段。
3. 生成 J 型立即数。
4. 计算跳转目标地址 PC + imm。
5. 将 PC + 4 写入 rd。
6. PC 更新为跳转目标地址。

---

# 11. Top-Level Integration

## 11.1 顶层模块

文件：

rtl/single_cycle/cpu_top.sv

顶层模块负责实例化并连接所有硬件模块。

## 11.2 顶层模块连接关系

### 取指部分

pc_current
    |
    v
inst_mem
    |
    v
inst

### 译码部分

inst
    |
    v
instr_decoder
    |
    +---- opcode
    +---- rd
    +---- rs1
    +---- rs2
    +---- funct3
    +---- funct7

### 立即数部分

inst
    |
    v
imm_gen
    |
    v
imm

### 控制部分

opcode
funct3
funct7
    |
    v
control_unit
    |
    +---- reg_write
    +---- mem_read
    +---- mem_write
    +---- alu_src
    +---- branch
    +---- jump
    +---- alu_ctrl
    +---- wb_sel

### 数据通路部分

rs1、rs2
    |
    v
reg_file
    |
    +---- rs1_data
    +---- rs2_data
             |
             v
            ALU
             |
             +---- result
             |
             v
         data_mem
             |
             v
        writeback mux
             |
             v
         reg_file

### PC 更新部分

pc_current
    |
    +---- PC + 4
    |
    +---- PC + imm
    |
    v
PC MUX
    |
    v
pc_next
    |
    v
pc_reg

## 11.3 顶层端口

Inputs:

- clk
- rst_n

Outputs:

- debug_pc[31:0]
- debug_inst[31:0]

顶层负责连接内部模块，不重复实现各模块已经完成的功能。

---

# 12. Simulation and Verification Requirements

## 12.1 模块级验证

每个模块必须建立独立 Testbench。

| 模块 | 验证重点 |
|---|---|
| instr_decoder | 指令字段提取 |
| imm_gen | 四种立即数格式和符号扩展 |
| control_unit | 控制信号组合 |
| branch_unit | BEQ、BNE 条件判断 |
| pc_reg | 复位和 PC 更新 |
| reg_file | 双端口读取、写入、x0 |
| alu | 四种基本运算 |
| inst_mem | 指令读取 |
| data_mem | LW、SW 读写 |
| mux2 | 两路选择 |

## 12.2 顶层验证

顶层 Testbench 必须验证：

1. 连续执行多条指令。
2. 寄存器运算结果正确。
3. LW、SW 数据访问正确。
4. BEQ、BNE 分支结果正确。
5. JAL 跳转地址正确。
6. JAL 返回地址写回正确。
7. PC 更新正确。
8. 所有 10 条指令均能正常执行。

## 12.3 仿真工具

编译工具：

Icarus Verilog

仿真工具：

VVP

波形工具：

GTKWave

FPGA 综合：

Vivado

---

# 13. Engineering Development Sequence

整个 S0 单周期 CPU 按照以下顺序搭建。

| 阶段 | 工作内容 | 主要负责人 |
|---|---|---|
| 1 | 工程目录与公共定义 | 张昊朗 |
| 2 | Decoder | 张昊朗 |
| 3 | Immediate Generator | 张昊朗 |
| 4 | PC Register、InstMem | 赖心然 |
| 5 | Register File | 赖心然 |
| 6 | ALU、MUX | 赖心然 |
| 7 | Control Unit | 张昊朗 |
| 8 | Data Memory | 赖心然 |
| 9 | Branch Unit | 张昊朗 |
| 10 | 顶层数据通路集成 | 双方协作 |
| 11 | 顶层 Testbench | 张昊朗 |
| 12 | 功能仿真与波形检查 | 双方协作 |
| 13 | Vivado 工程与 FPGA 综合 | 双方协作 |

---

# 14. Development Constraints

1. 本文件规定 S0 单周期 CPU 的整体数据通路。
2. 所有模块接口必须遵循 `module_interface.md`。
3. 所有公共编码必须遵循 `riscv_defs.vh`。
4. 不允许模块之间出现端口名称和位宽不一致。
5. 不允许擅自修改数据通路结构。
6. 模块内部实现可以优化，但不得破坏统一接口。
7. 顶层集成前必须完成模块级验证。
8. 所有功能必须通过仿真验证，不得仅凭代码编写完成就认定实现成功。
9. S0 阶段只要求实现规定的 10 条指令。
10. 五级流水线属于后续阶段，不纳入本文件的单周期实现范围。

---

# 15. Future Expansion: P1 Pipeline CPU

在 S0 单周期 CPU 完成并通过验证后，进入 P1 扩展阶段。

主要扩展内容：

1. 扩展至 37 条指令。
2. 增加 XOR、移位、比较等 ALU 功能。
3. 增加 LUI、AUIPC、JALR。
4. 增加完整的条件分支指令。
5. 扩展字节、半字、字访存。
6. 建立 IF、ID、EX、MEM、WB 五级流水线。
7. 增加流水线寄存器。
8. 增加数据前递机制。
9. 增加 Load-Use 冒险处理。
10. 增加控制冒险处理。

P1 阶段在 S0 基础上扩展，不直接替换已经验证通过的 S0 版本。

