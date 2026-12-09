# Methods and limits

## Integration and tangent dynamics

Fixed-step methods use the absolute time grid and shorten the final step. Adams–Bashforth starts with Heun and uses the actual previous and current widths. The adaptive Dormand–Prince 5(4) pair takes seven derivative evaluations per attempt (no FSAL cache); it uses the scaled RMS estimate, then grows or shrinks the next step by bounded factors. Backward Euler and implicit midpoint solve a residual with finite-difference Newton, reporting failures rather than accepting a last unconverged iterate. On separable mechanics, velocity Verlet requires a position-only acceleration (possibly with explicit time); the canonical double pendulum instead uses implicit midpoint.

Flow tangents and states are advanced by the same RK4 stages. QR restarts orthonormal directions at block boundaries. Dense QR costs cubic time in state dimension for the full spectrum and stores a quadratic tangent block; history storage grows with the number of QR boundaries. Very long blocks can hide contracting directions in roundoff. An undefined Jacobian, for example at the Tent Map kink, stops the analysis. The one-vector estimator needs a component along a leading direction. For forced flows, tangents describe state perturbations with fixed driving phase; a phase-augmented spectrum would be a different problem.

## Sections, continuation and bifurcation

A scalar event is evaluated at accepted samples; a signed crossing is located by linear interpolation. Interior zero samples are counted only when their neighboring nonzero values have opposite signs. A zero at the end of the trajectory uses a one-sided convention. The output includes the residual at the approximate crossing. This is not a terminal event integrator or a dense output solver, and crossings inside one sample interval can be missed. Natural-parameter continuation applies Newton to equilibria or map cycles, rejecting a return before the requested primitive period. It does not traverse branch folds or classify Hopf points. The Logistic cascade brackets roots of the superstable condition, then separately solves a primitive-orbit equation with multiplier −1 in the corresponding interval. Additional levels eventually need higher precision.

## Fractals and estimator scaling

The Mandelbrot kernel implements pixel-by-pixel, vectorized, and active-mask row blocks. `iterations=0` means no escape was observed within the budget, not proof of membership. The active path has `O(width × block_rows)` working storage in addition to the output; all methods have worst-case work proportional to pixels × iteration budget. Newton pixels report label 0 for exhausted iterations, 1–3 for known roots, 4 for near-zero derivative and 5 for a nonfinite iterate. Box counting fits an explicitly chosen range of scales using a fixed origin after translation to the componentwise minima. Correlation counting uses unordered pairs and excludes separation no greater than the Theiler window; it rejects fit scales with zero or saturated correlation. It is quadratic in the sample count but avoids a full distance matrix.

## Time series and feedback

- Average mutual information uses fixed-width bins and returns the first interior minimum if found. False nearest neighbors evaluates two geometric tests with explicit thresholds and an exclusion window. Rosenstein fits user-specified steps and reports counts and mean logarithmic distance; all three estimators depend on sampling and tuning. Permutation entropy excludes ties; recurrence divides by eligible pairs and reports determinism for diagonal runs of the specified minimum length.
- Seeded phase surrogates preserve Fourier magnitudes; IAAFT preserves the observed values and reports its spectral residual. A surrogate generator is not by itself a statistical rejection test. Validate any time-series inference against periodic and noise controls.
- OGY computes local scalar parameter feedback near a fixed point and bounds its change; the linear calculation does not guarantee global capture. Pyragas uses a prescribed negative-time history and Heun with interpolated delay, `dt <= delay`; it is a single-delay demonstration, not a general DDE solver. Synchronization advances the drive and response at the same stages and measures integrated squared coupling input.

References: [bibliography](../references.bib). Verified numerical examples: [validation](../validation/results.md).
