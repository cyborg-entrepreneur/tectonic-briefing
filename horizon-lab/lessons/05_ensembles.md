# 05 · Ensembles

**Exercises:** `exercises/05_ensembles.jl` · **Check:** `check(5)`

## Why this matters

One run of a stochastic model is one draw from a distribution. Every claim made from an ABM is
a claim about that distribution, so the experimental design around the model matters as much
as the model. This module is the minimum statistical kit.

## The ideas

**Monte Carlo error.** With $n$ independent replicates of standard deviation $s$, the mean is
known to about $s/\sqrt{n}$. Halving the error costs four times the runs. Decide the precision
you need first, then compute $n = \lceil (z s / h)^2 \rceil$.

**The bootstrap.** When the statistic is not a mean, or its sampling distribution is not
normal, resample your replicates with replacement and recompute. The spread of the recomputed
values estimates the sampling uncertainty.

**Common random numbers.** To compare two parameter settings, run both from the same seeds.
The difference $Y_a - Y_b$ then has variance
$\mathrm{Var}(Y_a) + \mathrm{Var}(Y_b) - 2\,\mathrm{Cov}(Y_a, Y_b)$, and the shared noise makes
the covariance large. In the exercise the noise cancels exactly. In a real ABM it cancels until
the two runs' histories diverge, which is itself a measurement: module 7 and the capstone use
that divergence as the object of study.

**Two kinds of variance.** With parameter draws $\theta$ and seeds $\omega$,

$$\mathrm{Var}(Y) = \underbrace{\mathrm{Var}_\theta\big(\mathbb{E}[Y \mid \theta]\big)}_{\text{between: reducible by learning } \theta} + \underbrace{\mathbb{E}_\theta\big[\mathrm{Var}(Y \mid \theta)\big]}_{\text{within: irreducible given the model}}$$

The first term is epistemic, the second aleatory. Which is larger tells you whether better data
or more replicates would help, and how much could ever be gained.

**Threads.** `Threads.@threads` over replicates is safe when each replicate owns its RNG and
writes to its own slot. Start Julia with `--threads=auto`.

## Where this frame is weaker

The split into epistemic and aleatory is relative to the model. Noise that is "irreducible" in
a coarse model may be structure in a finer one, and the whole decomposition is silent about
the possibility that the model class is wrong. Modules 13 to 15 are about that third category.

## Push further

- Replace the mean in `bootstrap_ci` with the 99th percentile and watch the interval for a
  heavy-tailed sample (module 9) fail to settle.
- Apply `paired_differences` to your Schelling model for `tol = 0.375` against `0.4`. How many
  sweeps pass before the paired runs stop tracking each other?

## References

- Law (2015). *Simulation Modeling and Analysis*, 5th ed. (variance reduction chapters).
- Efron and Tibshirani (1993). *An Introduction to the Bootstrap.*
- Der Kiureghian and Ditlevsen (2009). *Aleatory or epistemic? Does it matter?* Structural Safety 31.
