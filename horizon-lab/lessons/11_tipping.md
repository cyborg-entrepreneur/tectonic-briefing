# 11 · Tipping points

**Exercises:** `exercises/11_tipping.jl` · **Check:** `check(11)`

## Two kinds of tipping

**Cascades from heterogeneity.** In Granovetter's model each person joins a collective action
once enough others have. With thresholds $0, 1, 2, \dots, 99$ everyone ends up in. Change one
person's threshold from 1 to 2 and exactly one person acts. The two populations have
practically identical distributions of preferences and opposite outcomes. The aggregate is not
a smooth function of the micro-distribution, so surveys of attitudes cannot forecast it.

**Bifurcations from feedback.** The system $\dot x = -x^3 + x + h$ has two stable states for
$|h| < h_c = 2/(3\sqrt3) \approx 0.385$. Push $h$ past $h_c$ and one of them disappears in a
fold (saddle-node) bifurcation; the state jumps to the other branch. Bringing $h$ back does not
undo the jump until $-h_c$: this is hysteresis, and it is why "reverse the cause" can fail as a
remedy.

## Can a tipping point be seen coming?

Near a fold the restoring force toward the current equilibrium weakens. Linearising,
perturbations decay at rate $|f'(x^*)| \to 0$. A system kicked by noise therefore shows
*critical slowing down*: lag-1 autocorrelation rises toward 1 and variance grows. Exercise 11.4
measures both on a simulated approach, with Kendall's $\tau$ as the trend statistic.

## Julia craft

Euler–Maruyama is Euler's method plus a $\sigma\sqrt{\mathrm{d}t}\,\xi$ kick; the $\sqrt{\mathrm{d}t}$ is
the part people forget. `rolling(f, x, w)` takes a function argument and uses `@view` so the
windows are not copied.

## Where this frame is weaker

Early-warning signals have a mixed record outside simulations, for identifiable reasons.

- They are specific to bifurcation-induced tipping with slow forcing. A large shock
  (noise-induced tipping) or forcing that outruns the system's response (rate-induced tipping)
  gives no warning. Granovetter cascades give none either.
- Rising autocorrelation has other causes, including trends in the noise itself.
- Selection bias: studying only systems that did tip inflates apparent skill (Boettiger and
  Hastings call this the prosecutor's fallacy).
- Window length, detrending and sampling interval are free choices. In 11.4 the series is
  thinned to every tenth step because at the raw step the autocorrelation is already near 1.

The honest summary is that these indicators measure loss of resilience, which is informative,
and do not give the time of a transition.

## Push further

- Give the Granovetter population normally distributed thresholds and sweep the standard
  deviation. Where does the equilibrium jump?
- Repeat 11.4 for 200 seeds and compute the distribution of Kendall's $\tau$. Then do the same
  for a system with *no* approaching bifurcation. How often would you raise a false alarm?
- Ramp $h$ ten times faster. Where does the system actually tip relative to $h_c$?

## References

- Granovetter (1978). *Threshold models of collective behavior.* American Journal of Sociology 83.
- Scheffer et al. (2009). *Early-warning signals for critical transitions.* Nature 461.
- Ashwin, Wieczorek, Vitolo, Cox (2012). *Tipping points in open systems: bifurcation, noise-induced and rate-dependent examples in the climate system.* Philosophical Transactions of the Royal Society A 370.
- Boettiger and Hastings (2012). *Early warning signals and the prosecutor's fallacy.* Proceedings of the Royal Society B 279.
- Strogatz (2015). *Nonlinear Dynamics and Chaos*, 2nd ed.
