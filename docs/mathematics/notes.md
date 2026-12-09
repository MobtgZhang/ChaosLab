# Mathematical notes

Use `run_experiment` to reproduce the examples, and the [bibliography](../references.bib) for mathematical background.

## 1. Dynamical systems

A map gives $x_{n+1}=F(x_n)$ and a flow solves $\dot{x}=f(t,x)$. States inside a solver are columns, trajectories stored as rows. Compare a numerically resolved orbit over a short time, or compare invariants and statistics over long chaotic runs.

## 2. Ordinary differential equations

For $\dot{x}=-x$ with $x(0)=1$, separation of variables gives $x(t)=e^{-t}$. E05 compares results at a fixed endpoint. Duffing, unlike Lorenz, depends on driving phase: identical states at different times can have different derivatives.

## 3. Numerical integration

On a sufficiently smooth, stable problem, method order $p$ gives an endpoint error proportional to $h^p$ until other errors dominate. Fit the slope of $\log(E)$ against $\log(h)$ on a resolved range; E05 estimates this slope rather than asserting that one small error establishes an order.

## 4. Linear stability

For maps, fixed points solve $F(x)-x=0$ and local attraction requires multipliers strictly within the unit circle. For flows, equilibria solve $f(x)=0$ and attraction requires negative real parts. Equality in either test is inconclusive under linearization. Try `equilibrium('logistic_map',0.7,2.8)`.

## 5. Nonlinear dynamics

For classical Lorenz parameters, the nonzero equilibria have $z=\rho-1$ and $x=y=\pm\sqrt{\beta(\rho-1)}$. A Poincaré section records oriented intersections with a chosen surface and a return map pairs successive intersection coordinates. E01 reports a first-passage prediction horizon, not an asymptotic exponent.

## 6. Bifurcations

A flip bifurcation of a period-$p$ cycle satisfies $F^p(x)=x$ and $(F^p)'(x)=-1$. In the Logistic family, superstable points solve $F^{2^k}(1/2)=1/2$ instead. E03 and E04 distinguish orbit samples, true flips and superstable cycles.

## 7. Lyapunov exponents

Evolve $\dot{\Phi}=J_f\Phi$, or compose $J_F$ along a map trajectory. Orthogonalize periodically, sum $\log|R_{ii}|$ and divide by elapsed time or iterations. Lorenz has constant divergence $-\sigma-1-\beta$; E02 tests the stronger invariant that its spectrum sums to this value as well as individual convergence.

## 8. Fractal geometry

Cover a point sample by a square grid and fit the slope of $\log N(\epsilon)$ against $-\log\epsilon$. A Sierpinski gasket consists of three half-scale copies, giving the reference dimension $\log(3)/\log(2)$. E07 demonstrates saturation and finite-sample bias.

## 9. Hamiltonian dynamics

For the canonical double pendulum, $H(q,p)=p^TM(q)^{-1}p/2+V(q)$ and $\dot{q}=\partial_pH$, $\dot{p}=-\partial_qH$. Because $M$ depends on $q$, standard separable Verlet does not apply. Compare the normalized energy errors of RK4 and canonical midpoint in E06. For the torus Standard Map, the local derivative has determinant one; E08 combines this check with orbit plots at several kicks.

## 10. Nonlinear time series

Delay coordinates $(x_i,x_{i+\tau},\ldots)$ use rows with complete observations. Neighbor algorithms exclude indices within a Theiler window. E09 gives a known chaotic signal, periodic control, and white-noise control; a slope fitted in a short window need not classify their origins.

## 11. Chaos control

For identical drive and response systems under linear coupling, the measured error is $\|y-x\|$. The local transverse equation is $\dot{\eta}=[J(x)-K]\eta$. E10 compares several gains; it reports both finite-window settling and an input cost, so a shorter settling time is not the only criterion.

## 12. Numerical verification

An independent check can use an analytic solution, area preservation, a divergence identity, an independent algorithm or replication under changed settings. Do not use agreement between long, pointwise chaotic trajectories as the main correctness test. See the [validation notes](../validation/results.md) for measured errors and gaps.
