# 15 · Uncertainty quantification for simulation models

**Exercises:** `exercises/15_uq_calibration.jl` · **Check:** `check(15)`

## Turning the tools on the model itself

So far the uncertainty was in the world being modelled. An ABM is also an uncertain object:
its parameters are guessed, many parameter sets fit equally well, and its structure is one
choice among many. This module is the kit for stating honestly what a model does and does not
pin down.

## Which inputs matter: Sobol indices

Decompose the output variance over independent inputs:

$$S_i = \frac{\mathrm{Var}\big(\mathbb{E}[Y \mid X_i]\big)}{\mathrm{Var}(Y)}, \qquad S_{Ti} = \frac{\mathbb{E}\big[\mathrm{Var}(Y \mid X_{\sim i})\big]}{\mathrm{Var}(Y)}.$$

$S_i$ is the share explained by $X_i$ alone; $S_{Ti}$ includes every interaction involving it.
$S_{Ti} - S_i$ is the interaction share, and $S_{Ti} \approx 0$ licenses fixing the input.
In the Ishigami test function the third input has $S_3 = 0$ and $S_{T3} = 0.24$: one-at-a-time
sensitivity analysis would declare it irrelevant. Saltelli's design gets all indices from
$N(d+2)$ runs.

## Calibration without a likelihood: ABC

An ABM's likelihood is almost never available. Approximate Bayesian computation replaces it
with simulation: draw parameters from the prior, simulate, keep those whose summary statistics
land near the data. As the tolerance shrinks the kept sample approaches the posterior given
the summaries; as it grows you get the prior back (15.2 shows both).

## Guarantees that do not depend on the model: conformal prediction

Hold out $n$ calibration points, compute the absolute errors of any predictor, and take the
$\lceil (n+1)(1-\alpha) \rceil$-th smallest as a radius. Intervals of that radius cover a new
exchangeable point with probability at least $1-\alpha$. The predictor may be wrong and the
noise may have infinite variance; 15.3 arranges both, and coverage holds.

## Sloppiness

For most multi-parameter models the eigenvalues of the Fisher information $J^\top J$ are
spread roughly evenly over many decades. A few combinations of parameters are tightly
constrained and the rest are nearly free. Individual parameters are then unidentifiable even
from perfect data, while *predictions* that depend only on the stiff combinations remain
sharp. For calibration this means reporting parameter values is often meaningless and
reporting predictive distributions is not.

## Julia craft

`partialsortperm(d, 1:m)` finds the $m$ smallest without a full sort. `Symmetric(J' * J)`
tells `eigvals` to use the symmetric solver and return real, sorted values.

## Where this frame is weaker

- Sobol indices attribute *variance* over a *chosen input range* with *independent* inputs.
  Change the range and the ranking changes; heavy-tailed outputs (module 9) make variance the
  wrong summary.
- ABC is only as good as its summary statistics. Insufficient summaries give a confident
  posterior about the wrong thing, and nothing in the output warns you.
- Conformal coverage is *marginal* and assumes exchangeability. It says nothing about any
  particular case and fails under distribution shift, which is the usual situation when a
  model is used for a decision that changes the system.
- All of it is conditional on the model structure. None of these methods can report that the
  mechanism is wrong. Comparing structurally different models against held-out patterns is the
  only partial remedy, and it is not automatic.

## Push further

- Compute Sobol indices for your Schelling model with inputs (tolerance, density, grid size)
  and output final segregation. Which interactions dominate?
- Calibrate the tolerance of your Schelling model by ABC against an "observed" segregation
  index generated at a known value.
- Make the conformal radius depend on $x$ (normalised scores) and compare interval widths.

## References

- Saltelli et al. (2008). *Global Sensitivity Analysis: The Primer.* Wiley.
- Saltelli et al. (2010). *Variance based sensitivity analysis of model output.* Computer Physics Communications 181.
- Beaumont, Zhang, Balding (2002). *Approximate Bayesian computation in population genetics.* Genetics 162.
- Vovk, Gammerman, Shafer (2005). *Algorithmic Learning in a Random World.* Springer.
- Angelopoulos and Bates (2023). *Conformal prediction: a gentle introduction.* Foundations and Trends in Machine Learning 16.
- Gutenkunst et al. (2007). *Universally sloppy parameter sensitivities in systems biology models.* PLoS Computational Biology 3.
- Transtrum et al. (2015). *Sloppiness and emergent theories in physics, biology, and beyond.* Journal of Chemical Physics 143.
