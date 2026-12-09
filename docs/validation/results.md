# Reproduction and validation

## Local baseline

Environment: Ubuntu 26.04.1 LTS, GNU Octave 11.1.0 (Ubuntu package `11.1.0-3`), Intel Core i5-10505 host with about 14.9 GiB RAM. CLI exports used gnuplot; the interactive smoke test used Qt under Xvfb. Core numerical checks needed no Octave packages. A clean Ubuntu 26.04 container also passed the numerical, headless graphics, and Qt checks using the workflow's package list. These are not release certification for MATLAB or other platforms.

| Check | Observed |
| --- | --- |
| E01 first crossing of separation 1 | 24.56 time units by default; 25.21 when halving `dt`; 28.23 when reducing the initial perturbation tenfold |
| Euler / Heun / RK4 order from E05 | 1.0179 / 2.0316 / 4.0346 |
| E02 spectrum, `dt=0.01` | (0.902288, 0.000497, −14.569349); sum error relative to −41/3: 0.0001021; Kaplan–Yorke 2.06196 |
| E02 with `dt=0.005`, same physical duration | (0.905318, −0.002147, −14.569831) |
| E04 final gap ratios | 4.669157181 (superstable) and 4.669132151 (separately solved flip points) |
| E06 maximum normalized energy error, `dt=0.02` → `0.01` | RK4: 1.31e−3 → 3.86e−5; canonical midpoint: 7.52e−3 → 1.64e−3 |
| E07 box-count estimates at the three sample counts | 1.552989, 1.592846, 1.554498 vs. log(3)/log(2) ≈ 1.584963 |
| E08 maximum Standard Map determinant deviation | 2.22e−16 on the initial grid |
| E09 fitted rates for Lorenz, sine and seeded noise | 1.6917, −0.0116 and 0.5245 per time unit; the noise result shows why the slope alone is not a classifier |
| E10, gains 2 / 5 / 10 | Time below the threshold until the end: 4.86 / 1.78 / 0.88; integrated input cost rises from 113.1 to 545.7 |

E02 uses 100 transient and 1,000 measured time units with a QR interval of 0.1; changes in individual finite-time estimates under refinement are expected. E06 compares accuracy over one finite time window, not long-term superior energy conservation by either method. Other observations are conditional on the [presets](../../configs/presets/experiments.json); see the MAT/CSV files for the full series and parameters.

## Validation targets

| Run | Coverage |
| --- | --- |
| `make test` | Seven groups: model values and domains, Jacobians, analytic solver error and failure paths, Lyapunov invariants, bifurcation, fractals, serialization and extension algorithms |
| `make test-long` | All seven groups with both independently stepped E02 baseline runs |
| `make test-graphics` | PNG decode and dimensions, animation frame count, data-curve widths and point-only bifurcation markers, SVG and PDF files |
| `make test-gui` | Qt initialization and Dynamics, Bifurcation, Fractals callbacks |
| `make experiments` | Ten presets executed and their MAT/CSV/JSON/PNG assets generated |
| `make benchmark` | Three suites with first-call and repeated timings and numerical agreement checks |

## Performance spot check

At 128×128, 100 escape iterations, medians were about 8.51 s (scalar), 0.0563 s (full matrix) and 0.0173 s (active row blocks); counts agreed pixelwise. At 512×512 the scalar method was skipped by the default resource guard, and the two remaining paths still agreed pixelwise. For a 120-point map scan, the median times were about 3.42 s (generic scalar) and 0.054 s (vectorized) with zero observed state difference. These timings were obtained while other validations ran; run `make benchmark` to regenerate the repeat vectors locally in `results/benchmarks.mat` rather than treating these values as machine-independent performance claims. The reported array bytes are **not** RSS. For a peak-RSS measurement, use `/usr/bin/time -v make benchmark` and record that it measures the process tree's maximum rather than attributing peaks to individual algorithms.
