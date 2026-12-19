# 06 · Sensitive dependence and the predictability horizon

**Exercises:** `exercises/06_lyapunov.jl` · **Check:** `check(6)`

## The claim

In a chaotic system two states that start a distance $\delta_0$ apart separate, on average, as

$$\delta(t) \approx \delta_0\, e^{\lambda t},$$

where $\lambda > 0$ is the largest Lyapunov exponent. A forecast is useless once the error
reaches some tolerance $\Delta$, which happens at

$$T = \frac{1}{\lambda} \ln\frac{\Delta}{\delta_0}.$$

The dependence on measurement precision is logarithmic. Measuring the initial state a thousand
times better buys $\ln(1000)/\lambda \approx 6.9/\lambda$ more time, and a million times better
buys only twice that. This is the cleanest statement of a hard limit to prediction in a fully
deterministic, fully known system.

## Computing $\lambda$

For a one-dimensional map $x_{t+1} = f(x_t)$ the exponent is the orbit average of
$\ln |f'(x_t)|$. For the logistic map at $r = 4$ it equals $\ln 2$ exactly: one bit of
information about the initial condition is lost per step.

For a flow, Benettin's method follows two trajectories. Their separation is measured and
rescaled back to $\delta_0$ at regular intervals so that it stays infinitesimal, and the
logarithms of the stretch factors are accumulated. For Lorenz's 1963 system with the classical
parameters, $\lambda \approx 0.906$.

## Julia craft

`rk4_step(f, u, dt)` takes the right-hand side as an argument. Functions are ordinary values
and Julia specialises `rk4_step` for each `f`, so the abstraction is free. The vector version
here allocates; the `StaticArrays` package would remove that.

## Where this frame is weaker

Three objections, each serious.

1. **$\lambda$ describes infinitesimal errors.** Real errors are finite and saturate at the
   size of the attractor. In systems with many scales, small-scale errors grow fastest and
   then contaminate larger scales, and the horizon can be *finite even as $\delta_0 \to 0$*
   (Lorenz 1969). The formula above is then optimistic.
2. **Model error usually dominates.** The horizon formula assumes the equations are right. For
   social and economic systems the binding constraint is not knowing the rule, and no
   improvement in initial conditions touches that.
3. **Most ABMs are stochastic and discrete**, so a derivative-based exponent is not even
   defined. The idea survives as *damage spreading*, the subject of module 7.

A further caution: a positive exponent does not make everything unpredictable. Lorenz's
attractor, its statistics and its climate are stable and forecastable while its weather is not.

## Push further

- Plot $\lambda(r)$ for $r \in [2.5, 4]$ with `UnicodePlots.lineplot` and find the periodic
  windows.
- Vary `renorm` and `d0` in `lyap_benettin`. When does the estimate break, and why?
- Estimate the *distribution* of `empirical_horizon` over 200 starting points. How wide is it
  relative to its mean?

## References

- Lorenz (1963). *Deterministic nonperiodic flow.* Journal of the Atmospheric Sciences 20.
- Lorenz (1969). *The predictability of a flow which possesses many scales of motion.* Tellus 21.
- Benettin, Galgani, Giorgilli, Strelcyn (1980). *Lyapunov characteristic exponents for smooth dynamical systems and for Hamiltonian systems.* Meccanica 15.
- Datseris and Parlitz (2022). *Nonlinear Dynamics: A Concise Introduction Interlaced with Code.* Springer. (Julia throughout.)
