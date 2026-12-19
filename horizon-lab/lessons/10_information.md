# 10 · Information: entropy rate, stored structure, directed influence

**Exercises:** `exercises/10_information.jl` · **Check:** `check(10)`

## Predictability as a quantity

Information theory gives prediction limits that do not depend on any model of the mechanism.

**Entropy rate.** For a stationary process, $h = \lim_{L\to\infty} [H(L) - H(L-1)]$, where
$H(L)$ is the entropy of words of length $L$. It is the irreducible uncertainty per symbol
after all the structure in the past has been used. A fair coin has $h = 1$ bit; a periodic
sequence has $h = 0$. For a chaotic map, $h$ under a generating partition equals the sum of
the positive Lyapunov exponents (Pesin), which ties this module to module 6.

**Excess entropy.** $E = \lim_{L\to\infty} [H(L) - hL]$ is the mutual information between the
whole past and the whole future: how much of what looks random at short range is really
memory. The fair coin and the period-2 sequence are both "simple", at opposite ends: one has
$h = 1, E = 0$, the other $h = 0, E = 1$. Interesting processes have both. The golden-mean
process (no two consecutive 1s) has $h = 2/3$ and $E = H(1/3) - 2/3 \approx 0.25$ bits.

These two numbers separate questions that are usually run together: *how unpredictable is it*
($h$) and *how much must I remember to predict it as well as possible* ($E$ and its relatives).

**Permutation entropy.** For real-valued series, replace each window by the ordering of its
values. Deterministic dynamics forbid some orderings (the logistic map at $r = 4$ never
produces three successive decreases), so their permutation entropy sits below that of noise.

**Transfer entropy.** $T_{X\to Y} = I(Y_{t+1}; X_t \mid Y_t)$: how much the past of $X$ improves
prediction of $Y$ beyond $Y$'s own past. Unlike correlation it has a direction.

## Julia craft

Tuples are hashable values, so `Dict` counting of words `Tuple(@view s[i:i+L-1])` needs no
encoding step. Generators passed to a function avoid building the list of words at all.

## Where this frame is weaker

Plug-in entropy estimates are biased downward, badly so once the number of possible words
($2^L$) approaches the sample size. An entropy rate that keeps falling as you raise $L$ is
usually undersampling, not hidden order. Transfer entropy is not causation: a common driver
with different delays produces it, and for Gaussian variables it is equivalent to Granger
causality with all the same caveats. Both measures are properties of a process *as observed
through a chosen partition*; coarse-grain differently and the numbers change.

## Push further

- Plot $H(L) - H(L-1)$ against $L$ for the golden-mean process at sample sizes $10^3$ to
  $10^6$ and watch the bias appear.
- Compute transfer entropy in both directions between two agents' action series in your
  capstone model.
- Estimate the entropy rate of the logistic map at $r = 4$ using the partition at $x = 1/2$
  and compare with $\ln 2$ nats.

## References

- Cover and Thomas (2006). *Elements of Information Theory*, 2nd ed.
- Crutchfield and Feldman (2003). *Regularities unseen, randomness observed: levels of entropy convergence.* Chaos 13.
- Bialek, Nemenman, Tishby (2001). *Predictability, complexity, and learning.* Neural Computation 13.
- Bandt and Pompe (2002). *Permutation entropy: a natural complexity measure for time series.* Physical Review Letters 88.
- Schreiber (2000). *Measuring information transfer.* Physical Review Letters 85.
