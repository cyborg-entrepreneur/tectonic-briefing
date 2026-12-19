# 09 · Heavy tails

**Exercises:** `exercises/09_heavy_tails.jl` · **Check:** `check(9)`

## Why this limits prediction

A distribution with survival function $P(X > x) \sim x^{-\alpha}$ has finite moments only of
order below $\alpha$. For $\alpha \le 2$ the variance is infinite and the central limit theorem
in its usual form does not apply; for $\alpha \le 1$ there is no mean to estimate. Even when
the moments exist, sample averages converge slowly and one observation can dominate the sum.
Forecasts of aggregates in such a world are forecasts of whether the next extreme arrives.

## Tools

**Sampling.** Inverse transform: $X = x_{\min} U^{-1/\alpha}$.

**Hill's estimator.** From the $k$ largest observations,
$\hat\alpha = k \big/ \sum_{i=1}^{k} \ln\!\big(x_{(i)}/x_{(k+1)}\big)$. It is the maximum
likelihood estimate if the tail above $x_{(k+1)}$ is exactly Pareto. The choice of $k$ is a
bias–variance trade: plot $\hat\alpha$ against $k$ and look for a plateau.

**Max-to-sum ratio.** $R_n(p) = \max_i |x_i|^p \big/ \sum_i |x_i|^p \to 0$ if and only if
$\mathbb{E}|X|^p < \infty$. It needs no model, which makes it a good first diagnostic.

## Two mechanisms that generate power laws

**Multiplicative noise with a floor (Kesten).** $x_{t+1} = a_t x_t + b$ with random $a_t$,
$\mathbb{E}\ln a < 0$ but $P(a > 1) > 0$. The stationary tail is a power law whose exponent
$\kappa$ solves $\mathbb{E}[a^\kappa] = 1$. For lognormal $a$ this gives
$\kappa = -2\mu/\sigma^2$. Firm sizes, city sizes and wealth all have models of this form. Note
the link to module 8: the same multiplicative dynamics that break ergodicity make the tail.

**Self-organised criticality.** The Bak–Tang–Wiesenfeld sandpile is driven slowly and relaxes
through avalanches. With no tuned parameter it settles into a state where avalanche sizes have
no characteristic scale: most drops do nothing, a few reorganise the whole pile.

## Julia craft

`topple!` uses an explicit stack rather than recursion, the standard way to relax cascades
without overflowing the call stack. `partialsort` and `sort(x; rev = true)` are your friends
for order statistics.

## Where this frame is weaker

Power laws are claimed far more often than they are established. A straight line on log-log
axes is weak evidence: lognormal and stretched-exponential distributions look the same over two
decades. Clauset, Shalizi and Newman found many celebrated examples fail a proper test; Stumpf
and Porter argue that even valid fits rarely carry the mechanistic meaning attached to them.
The Hill estimator is biased for anything not exactly Pareto in the tail and, on dependent data
such as the Kesten series in 9.4, its error bars are much wider than the i.i.d. formula says.
The check tolerances there are loose for that reason. The durable lesson is narrower: test
whether the moments you intend to use exist.

## Push further

- Make a Hill plot ($\hat\alpha$ against $k$) for Pareto data and for lognormal data. Can you
  tell them apart?
- Fit the avalanche-size exponent of the sandpile and see how it moves with $L$.
- Connect to module 8: simulate $N$ multiplicative players with a small additive income floor
  and estimate the tail exponent of the wealth distribution.

## References

- Hill (1975). *A simple general approach to inference about the tail of a distribution.* Annals of Statistics 3.
- Kesten (1973). *Random difference equations and renewal theory for products of random matrices.* Acta Mathematica 131.
- Bak, Tang, Wiesenfeld (1987). *Self-organized criticality: an explanation of 1/f noise.* Physical Review Letters 59.
- Clauset, Shalizi, Newman (2009). *Power-law distributions in empirical data.* SIAM Review 51.
- Stumpf and Porter (2012). *Critical truths about power laws.* Science 335.
- Gabaix (2009). *Power laws in economics and finance.* Annual Review of Economics 1.
