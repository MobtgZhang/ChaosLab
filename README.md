# ChaosLab

**A GNU Octave laboratory for nonlinear dynamics, chaos, and computational mathematics.**

[简体中文](README.zh-CN.md) · [Tutorial](docs/tutorials/quickstart.md) · [Validation](docs/validation/results.md)

ChaosLab takes an equation from simulation to quantitative analysis, plots, and reproducible experiment records. The core is plain Octave: 15 models, eight ODE methods, six discrete maps, Lyapunov and bifurcation tools, fractals, nonlinear time series, and introductory chaos control.

## Quick start

```sh
sudo apt install octave make git
sudo apt install gnuplot-nox ghostscript fonts-freefont-otf  # headless figures
make test
make demo
```

```octave
startup;
model = model_registry('lorenz');
cfg = struct('tspan', [0 75], 'dt', 0.01, 'transient', 20);
run = simulate(model, cfg);             % time: N x 1; states: N x model.dimension
spec = lyapunov_spectrum(model, cfg);   % finite-time values, convergence and diagnostics
disp(spec.values);
[experiment, folder] = run_experiment('E04');
```

- `make experiments` runs E01–E10 from [JSON presets](configs/presets/experiments.json); numerical arrays, CSV metrics, resolved settings, metadata and figures go to `results/`.
- `make test-long`, `make test-graphics`, and `make test-gui` verify the long scientific baseline, headless exports, and Qt callbacks separately. GUI tests need Xvfb and `xauth`.
- `make benchmark` compares the implemented algorithms and writes `results/benchmarks.mat`. Timings describe the machine and workload, not universal speedups.
- `octave --gui --eval "startup; chaoslab"` opens the desktop workbench. Numerical routines do not require a desktop.

## Experiments

| ID | Question | ID | Question |
| --- | --- | --- | --- |
| E01 | How do nearby Lorenz trajectories separate? | E06 | How do RK4 and canonical midpoint affect pendulum energy? |
| E02 | Does the Lorenz spectrum sum to the divergence? | E07 | How sensitive is box counting to sampling and scale? |
| E03 | Where do Logistic periods double? | E08 | How does the Standard Map phase space change with coupling? |
| E04 | Do superstable and flip gaps approach the same ratio? | E09 | Can a finite divergence fit distinguish chaos from noise? |
| E05 | Are the observed ODE orders consistent with theory? | E10 | How much coupling and effort yield synchronization? |

Figures are generated locally, not checked in. Follow the gallery recipes for the [Lorenz attractor](gallery/attractors/README.md), [bifurcations](gallery/bifurcations/README.md), [fractals](gallery/fractals/README.md), and [animation](gallery/animations/README.md). See the [API contracts](docs/architecture/api.md), [methods and limitations](docs/algorithms/methods.md), and [mathematical notes](docs/mathematics/notes.md).

Validated on Ubuntu 26.04.1 with GNU Octave 11.1.0. MATLAB compatibility, pseudo-arclength/Hopf continuation, general DDE integration, and higher-precision cascades are not claimed. The repository retains its [MIT license](LICENSE); cite it with [CITATION.cff](CITATION.cff).
