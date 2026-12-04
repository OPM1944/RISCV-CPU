# S0 WSL 联调基线 s0-wsl-20261203

使用 WSL 工程已有的四个控制模块、四份控制侧 testbench 和现有公共头文件，合入 S0 数据通路压缩包的六个 RTL，并新增整机顶层、整机 testbench 和覆盖原 10 种指令的新镜像。组内原始测试程序及参考结果另行补齐。

在工程根目录用 Icarus Verilog 运行。

```bash
mkdir -p sim results
iverilog -g2012 -I rtl/common -s cpu_tb -o sim/s0_cpu.vvp rtl/single_cycle/*.sv tb/cpu_tb.sv
vvp sim/s0_cpu.vvp
```

程序由顶层的 `IMEM_INIT_FILE` 参数传给 IMEM，从仿真工作目录加载 `tests/s0_smoke.hex`。PC 从字节地址 0 启动，IMEM 与 DMEM 各为 256 个 32 位字。整机 tb 在仿真开始预装 DMEM 的两个字，保持低有效同步复位跨两个上升沿，并在下降沿释放。顶层在复位期间屏蔽 DMEM 的写使能。

| 检查项 | 预期 |
| --- | --- |
| 10 种指令 | ADD、SUB、AND、OR、ADDI、LW、SW、BEQ、BNE、JAL 均执行 |
| PC 路径（十六进制字节地址） | 00 → 04 → 08 → 0c → 10 → 14 → 18 → 1c → 20 → 24 → 2c → 30 → 38 → 3c → 44 → 48 → 4c → 4c |
| x1 到 x8 | 5、3、8、2、1、7、8、0x40 |
| x0、x31 | 均为 0 |
| DMEM 地址 0x00、0x04 | 分别为 0、8 |
| 复位期的 Store | 地址 0x00 保持预装值 0xA1B2C3D4 |
| 运行证据 | 日志含 `PASS S0`，波形输出为 `results/s0_cpu.vcd` |

在 GTKWave 中打开 `results/s0_cpu.vcd` 可查看时钟、复位、PC、指令、访存使能及写回数据。
