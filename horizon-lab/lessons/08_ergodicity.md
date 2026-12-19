# 08 · Non-ergodicity

**Exercises:** `exercises/08_ergodicity.jl` · **Check:** `check(8)`

## The gamble

Each round your wealth is multiplied by 1.5 or by 0.6 with equal probability. The expected
multiplier is 1.05, so expected wealth grows 5% a round. Yet a single player's wealth, followed
through time, shrinks almost surely, because the typical per-round factor is
$\sqrt{1.5 \times 0.6} = \sqrt{0.9} \approx 0.949$.

Two different averages are in play:

$$g_{\text{ensemble}} = \ln \mathbb{E}[m] = \ln 1.05 > 0, \qquad g_{\text{time}} = \mathbb{E}[\ln m] = \tfrac12 \ln 0.9 < 0.$$

An observable is *ergodic* when its time average along one trajectory equals its average
across the ensemble. Wealth under multiplicative dynamics is not. The expectation is carried
by a vanishing fraction of astronomically lucky paths.

## What a finite population sees

Take $N$ players for $T$ rounds and compute the growth rate of their *average* wealth. For
$T$ small relative to $\ln N$ it is near $g_{\text{ensemble}}$; as $T$ grows it falls to
$g_{\text{time}}$, because the sample no longer contains the rare paths that carry the
expectation. Exercise 8.3 shows both limits. Any simulated ensemble is finite, so every ABM
with multiplicative outcomes lives somewhere on this crossover. Report where.

## Consequences

**Kelly.** Maximising the time-average growth rate of a favourable bet gives the stake
$f^* = p - (1-p)/b$. Betting more than this lowers long-run growth, and betting enough more
makes a favourable bet ruinous.

**Pooling.** If $N$ players share their proceeds equally each round, the common multiplier is
an average of $N$ draws, its fluctuations shrink, and the time-average growth rate rises
toward the ensemble rate. Four cooperators already turn this losing game into a winning one.
Cooperation needs no altruism here; it is variance reduction under multiplicative dynamics.

## Julia craft

Work in logarithms. Raw wealth after $10^5$ rounds underflows to zero. `logmeanexp` subtracts
the maximum before exponentiating, the standard guard for averaging quantities known only
through their logs.

## Where this frame is weaker

Ergodicity economics claims that people should, and do, maximise time-average growth, and that
this replaces expected-utility theory. The first part is close to an old result: maximising
expected *logarithmic* utility gives the same prescription, as Kelly, Latané and Samuelson's
exchange established decades ago. The strong claims are disputed. Doctor, Wakker and Wang
argue that the programme misdescribes expected-utility theory and that its experimental support
is thin; Samuelson's older point stands that maximising growth is not maximising welfare for
anyone with a finite horizon and different risk tolerance. What survives all sides is the
mathematical fact this module teaches: under multiplicative dynamics the ensemble mean is a
poor guide to any individual's experience.

## Push further

- Plot the crossover of `finite_ensemble_growth` against $T$ for $N = 10, 10^3, 10^5$.
- Simulate partial pooling (share a fraction $\tau$). How much sharing is needed for positive
  growth?
- In an additive game (win or lose a fixed amount) show that time and ensemble averages agree.

## References

- Kelly (1956). *A new interpretation of information rate.* Bell System Technical Journal 35.
- Peters (2019). *The ergodicity problem in economics.* Nature Physics 15.
- Peters and Adamou (2022). *The ergodicity solution of the cooperation puzzle.* Philosophical Transactions of the Royal Society A 380.
- Doctor, Wakker, Wang (2020). *Economists' views on the ergodicity problem.* Nature Physics 16.
- Samuelson (1971). *The "fallacy" of maximizing the geometric mean in long sequences of investing or gambling.* PNAS 68.
