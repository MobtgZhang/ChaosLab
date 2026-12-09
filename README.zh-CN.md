# ChaosLab｜非线性动力学实验室

[English](README.md) · [教程](docs/tutorials/quickstart.md) · [验证记录](docs/validation/results.md)

ChaosLab 用 GNU Octave 将数学模型、数值求解、定量分析、可视化和可复现实验接在一起。包括 9 个连续模型、6 个离散模型、8 种 ODE 方法，以及李雅普诺夫谱、分岔与延拓、分形维数、非线性时间序列和基础混沌控制。

```sh
sudo apt install octave make git
sudo apt install gnuplot-nox ghostscript fonts-freefont-otf  # 无头图形导出
make test
make demo
make experiments
```

```octave
startup;
model = model_registry('lorenz');
config = struct('tspan',[0 75],'dt',0.01,'transient',20);
result = simulate(model,config);
spectrum = lyapunov_spectrum(model,config);
disp(spectrum.values);
[experiment, folder] = run_experiment('E04');
```

- `make demo` 生成洛伦兹蝴蝶效应示例；`make experiments` 生成 E01–E10 的 MAT、CSV、JSON、PNG 和摘要。
- `make test-long` 检查洛伦兹长统计和步长敏感性；`make test-graphics` 与 `make test-gui` 分别验证图形导出与 Qt 工作站。
- `make benchmark` 保存三类性能基准。`octave --gui --eval "startup; chaoslab"` 打开桌面工作站。
- [接口](docs/architecture/api.md) 说明时间和迭代单位、暂态约定以及结果字段；[算法](docs/algorithms/methods.md) 说明适用条件与失败模式，[数学笔记](docs/mathematics/notes.md) 给出公式与验证思路。

图片和动画在本地生成，不纳入版本控制。参见[洛伦兹吸引子](gallery/attractors/README.md)、[分岔与蛛网图](gallery/bifurcations/README.md)、[分形](gallery/fractals/README.md)和[动画](gallery/animations/README.md)的复现说明。

本机验证平台：Ubuntu 26.04.1、GNU Octave 11.1.0。暂不声明 MATLAB 兼容性，也不将有限时间估计视为混沌的严格证明。项目保留已有的 [MIT 许可证](LICENSE)。
