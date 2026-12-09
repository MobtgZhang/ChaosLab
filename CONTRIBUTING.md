# Contributing

1. Run `make test` from the repository root on a supported GNU Octave installation. Use `make test-graphics` or `make test-gui` for plotting and UI changes.
2. Keep model callbacks pure, with a real state column as input and output. Provide defaults and literal parameter names; register the factory, and add checks against values computed independently. See [API contracts](docs/architecture/api.md).
3. Hooks for a new solver or estimator should remain independent of graphics. Document the units, boundary conditions, failure modes and reference properties. For a Jacobian, compare at smooth points where centered differences are meaningful.
4. Use two-space indentation and English identifiers in `.m` files. Keep functions short, preallocate large arrays, and do not depend on optional Octave packages in core. Do not `addpath(genpath(pwd))`: `lu.m` would shadow Octave's LU factorization.
5. Include the command, relevant configuration, and expected numerical tolerance in your pull request. Prefer error, convergence, and invariant tests over pointwise comparisons of long chaotic trajectories. Generated runs under `results/` are ignored; gallery additions need reproducible commands and captions.
