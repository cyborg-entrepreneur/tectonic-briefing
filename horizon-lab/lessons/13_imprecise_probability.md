# 13 · Imprecise probability

**Exercises:** `exercises/13_imprecise_probability.jl` · **Check:** `check(13)`

## Beyond a single prior

Risk is uncertainty with known probabilities. Knight's and Keynes's point was that many
decisions offer no basis for a unique probability at all. Standard Bayesian agents cannot
represent this: a uniform prior over an unknown proportion is a precise commitment, and it
behaves like one. The formal alternative is to let belief be a *set* of distributions.

## Credal sets and lower expectations

A credal set $\mathcal{P}$ is a convex set of probability distributions. The lower and upper
expectations of a payoff $f$ are

$$\underline{\mathbb{E}}[f] = \min_{p \in \mathcal{P}} \mathbb{E}_p[f], \qquad \overline{\mathbb{E}}[f] = \max_{p \in \mathcal{P}} \mathbb{E}_p[f].$$

Because expectation is linear in $p$, both are attained at extreme points, which is why a
vector of vertices suffices in code. The lower expectation is superadditive,
$\underline{\mathbb{E}}[f+g] \ge \underline{\mathbb{E}}[f] + \underline{\mathbb{E}}[g]$: hedges are worth
more than the sum of their parts, something no single prior can express.

## Decision rules

**Maxmin expected utility** (Gilboa and Schmeidler): choose the act with the highest lower
expectation. On Ellsberg's urn it produces the observed pattern, betting on red over black and
then on black-or-yellow over red-or-yellow, which violates the sure-thing principle and is
inconsistent with every single prior.

**α-maxmin** mixes lower and upper expectations, separating the *amount* of ambiguity (the
size of the set) from the *attitude* toward it ($\alpha$).

**ε-contamination**: $\{(1-\varepsilon)p_0 + \varepsilon q\}$. "My model is $p_0$, and with
weight $\varepsilon$ anything could be true." Its lower expectation has a closed form, which
makes it the cheapest way to put ambiguity-sensitive agents into an ABM.

## Updating and belief functions

Updating every prior in the set by Bayes' rule gives posterior bounds (13.4). A vacuous prior
$[0,1]$ stays vacuous forever: without some commitment there is no learning.

**Dempster–Shafer** theory assigns mass to *sets* of outcomes. Belief sums the mass that
implies $A$; plausibility sums the mass consistent with $A$. Dempster's rule combines
independent sources by intersecting their focal sets and renormalising away the conflict.

## Julia craft

`Set{Int}` hashes by content, so sets work directly as `Dict` keys. `sum(...; init = 0.0)`
makes empty sums well-defined. Generators inside `minimum` avoid temporaries.

## Where this frame is weaker

- **Dynamic inconsistency.** Maxmin agents can make plans they will not carry out and can pay
  to avoid free information. Fixes (rectangular prior sets) restrict the theory substantially.
  Al-Najjar and Weinstein argue the cure is worse than the Ellsberg "disease".
- **Dilation.** Conditioning on evidence can make *every* interval wider, whatever the
  evidence turns out to be (Seidenfeld and Wasserman).
- **Where does the set come from?** The theory moves the arbitrariness from choosing a prior
  to choosing a set, and results are sensitive to its boundary.
- **Dempster's rule under conflict.** Zadeh's example (13.6): two sources that nearly exclude
  a hypothesis combine to make it certain. Renormalising discards the conflict, which is the
  informative part.
- **It is still a closed world.** Every credal set lives on a fixed list of states. Ambiguity
  about probabilities is not the same as not having conceived the outcome. Module 14.

## Push further

- Reproduce dilation: a fair coin $X$, and $Y$ whose correlation with $X$ is completely
  unknown. Compute the bounds on $P(X = 1 \mid Y = y)$.
- Replace the Explorer of module 1 with an agent that chooses by ε-contamination maxmin and
  shrinks ε as observations accumulate.
- Combine Zadeh's two sources by averaging the mass functions instead. What changes?

## References

- Ellsberg (1961). *Risk, ambiguity, and the Savage axioms.* Quarterly Journal of Economics 75.
- Gilboa and Schmeidler (1989). *Maxmin expected utility with non-unique prior.* Journal of Mathematical Economics 18.
- Ghirardato, Maccheroni, Marinacci (2004). *Differentiating ambiguity and ambiguity attitude.* Journal of Economic Theory 118.
- Walley (1991). *Statistical Reasoning with Imprecise Probabilities.*
- Shafer (1976). *A Mathematical Theory of Evidence.*
- Seidenfeld and Wasserman (1993). *Dilation for sets of probabilities.* Annals of Statistics 21.
- Al-Najjar and Weinstein (2009). *The ambiguity aversion literature: a critical assessment.* Economics and Philosophy 25.
