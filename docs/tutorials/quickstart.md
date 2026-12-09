# Reproduce a scientific result

From the repository root:

```sh
make test
make demo
```

Then run the near-constant divergence check on the Lorenz spectrum:

```octave
startup;
[experiment, folder] = run_experiment('E02');
spectrum = experiment.data.spectrum.values;
disp([spectrum, sum(spectrum)-experiment.data.divergence]);
disp(experiment.data.dimension);
disp(folder);
```

E02 integrates a transient for 100 time units, then estimates exponents over 1,000 time units at two step sizes. The first PNG panel shows the convergence history and the second the error relative to the analytic divergence. The exported CSV contains elapsed time and the three QR estimates; the complete MAT record also stores the fine-step comparison. Use a shorter preliminary calculation for exploration:

```octave
short = run_experiment('E02',struct('tspan',[0,60],'transient',10,'compare_dt',0),'',false);
disp(short.data.spectrum.values);
```

To construct a map scan, with no figure or files written:

```octave
cfg = struct('n_iter',2256,'n_transient',2000);
scan = parameter_scan('logistic_map',cfg,1,linspace(2.5,4,601),256);
plot_bifurcation(scan);  % use a desktop Octave session for an interactive figure
```

Tips: use `n_transient`, not `transient`, for a map; use `make test-graphics` to check your rendering dependencies; use `octave --gui --eval "startup; chaoslab"` for the workbench. Do not interpret a missing period or positive finite-time slope on its own as proof of deterministic chaos.
