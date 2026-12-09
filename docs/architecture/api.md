# API contracts

Run `startup` from the repository root, or add only the root to the Octave path and call `startup` from anywhere. Use `model_registry()` for the model IDs and `model_registry(id)` to construct a descriptor. The continuous constructor directory is deliberately not on the global path: its required `lu.m` filename matches Octave's LU factorization. The registry constructs the model in that directory and restores the caller's directory. Accept model descriptors or IDs in public simulation and analysis functions.

## Model and simulation

| Field | Meaning |
| --- | --- |
| `id`, `name`, `type`, `dimension` | Identity and state shape; type is `continuous` or `discrete` |
| `state_names`, `parameter_names`, `x0`, `params` | State labels/default column, parameter labels/default row |
| `f(t,x,p)`, `map(x,p)` | Real state-column callbacks; one is required according to type |
| `jacobian(...)`, `analytic_jacobian` | Same arguments as the model callback; central differences fill in when absent |
| `autonomous`, `valid(p)`, `valid_state(x)` | Capability flag and parameter/initial state domain checks |
| `energy(x,p)`, `acceleration(t,q,p)` | Optional invariant or separable acceleration, respectively |

`simulate(model,config)` merges supplied fields over defaults. Continuous: `tspan=[0 50]`, `dt=0.01`, `solver='rk4'`, `transient=0`, `rtol=1e-6`, `atol=1e-9`, `max_steps=1e6`. `dt` is the **initial** step in RK45. Discrete: `n_iter=2000`, `n_transient=100`, `solver='map'`. Both include the initial sample. Output uses `time` (N×1), `states` (N×dimension), `retained` (a mask, not a crop), `model_id`, `parameters`, `config`, `solver`, `statistics`, `runtime`, `status`, and `metadata`. Time means physical time for a flow, and iteration count from zero for a map. The retention boundary is inclusive. Solver statuses distinguish nonconvergence, divergence, underflow and exhausted attempts; invalid arguments raise errors. For direct ODE calls use `[t,X,stats] = integrate(@rhs,[t0 tf],x0,options)`.

## Analysis and storage

- `lyapunov_spectrum(model,config)` discards the configured transient, then optionally excludes `qr_warmup` QR blocks. The RK4 tangent solver uses `qr_interval` in time units; discrete QR requires integer iteration intervals. Use `lyapunov_max` for a single propagated tangent. `values` is ordered for reporting; `history` columns follow the QR directions from the start and may cross. An exactly zero QR diagonal is reported as rank loss and contributes `-Inf`.
- `poincare_section(run,@(t,x) x(3)-25,1)` selects rising crossings. `poincare_section(run,period)` samples integer multiples of a drive period on the time axis. `return_map(section,component,lag)` returns consecutive or lagged coordinate pairs.
- `parameter_scan(model,config,index,values,count)` retains the **last** `count` samples for each parameter, yielding a `count × nParameters × dimension` array. Logistic exponents align with transitions that produce those samples. Other models use the scalar path; the exponent column is unavailable for multi-dimensional maps and flows. `continuation` uses the prior root as its next initial guess. `bifurcation_map` and `basin_attraction` accept a scalar metric or classifier callback.
- `run_experiment(id,overrides,output_root,render)` accepts `E01`–`E10` or an experiment name. It merges overrides into a JSON preset, runs the calculation without graphics, and optionally stores or renders it. Set `output_root=''` for no writes and `render=false` for no figure. With no output root and `render=true`, it displays a figure.
- `save_result(run,output_root)` saves a simulation on its own. A run directory never intentionally overwrites an earlier run. `trajectory.mat` stores the complete result, `metrics.csv` a named primary table, `config.json` resolved settings, `metadata.json` the engine/host report, and `summary.md` the interpretation. MAT/CSV are authoritative for nonfinite values; JSON encodes such values as `null`. Custom callbacks are recorded by name or expression, not reconstituted from results.
