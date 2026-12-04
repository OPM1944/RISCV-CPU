
# RISC-V CPU Design Project

## 1. Project Introduction

本项目是数字电路课程设计项目，目标是设计并实现一个基于 RISC-V 指令集的 32 位处理器。

项目采用分阶段开发方式：

- S0：32 位单周期 CPU
- S1：扩展指令集与功能验证
- S2：五级流水线 CPU
- S3：流水线冒险处理与性能优化

## 2. Project Structure

```text
RISC-V_CPU/
├── rtl/
│   ├── common/
│   ├── single_cycle/
│   └── pipeline/
├── tb/
├── tests/
├── sim/
├── vivado/
├── docs/
├── results/
└── README.md
```

## 3. Directory Description

| Directory | Description |
|---|---|
| rtl/common | 公共宏定义及通用模块 |
| rtl/single_cycle | 单周期 CPU 源代码 |
| rtl/pipeline | 五级流水线 CPU 源代码 |
| tb | Testbench 测试代码 |
| tests | 指令测试程序及测试数据 |
| sim | 仿真配置及运行脚本 |
| vivado | Vivado FPGA 工程文件 |
| docs | 架构图、模块接口及设计文档 |
| results | 仿真波形、日志及实验结果 |

## 4. Development Environment

- Operating System: Ubuntu (WSL)
- IDE: Visual Studio Code
- HDL: Verilog / SystemVerilog
- Simulation: Verilator / Icarus Verilog
- FPGA Development: Vivado

## 5. Current Progress

当前阶段：S0 单周期 CPU

当前任务：
1. 建立工程目录结构。
2. 统一全局宏定义。
3. 确定模块接口。
4. 实现单周期 CPU。
5. 完成指令仿真验证。

## 6. Development Rules

- 统一模块命名及接口规范。
- 公共定义集中管理。
- 单周期与流水线代码分开存放。
- 每个模块独立验证后再进行顶层集成。
- 保留测试代码、仿真日志及实验结果。
