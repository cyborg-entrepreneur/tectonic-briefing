# 14 · Novelty: probability for what is not on the list

**Exercises:** `exercises/14_novelty.jl` · **Check:** `check(14)`

## The problem

Probability theory starts from a sample space. Innovation, entrepreneurship and evolution keep
producing outcomes that were in nobody's sample space beforehand. This module collects the
mathematics that takes the next outcome possibly being *new* as a primitive.

## Exchangeable processes with an open-ended alphabet

The **Pitman–Yor process** assigns item $i$ to a brand-new type with probability
$(\theta + \sigma K)/(\theta + i - 1)$ and to existing type $k$ with probability
$(n_k - \sigma)/(\theta + i - 1)$, where $K$ is the number of types so far. With $\sigma = 0$
(the Chinese restaurant process) the number of types grows like $\theta \ln n$. With
$0 < \sigma < 1$ it grows like $n^\sigma$ and type sizes follow a power law. Novelty never
stops; it only slows.

## Estimating the unseen

Good and Turing, working on Enigma, estimated the total probability of all species not yet
observed as $N_1/N$: the number of types seen exactly once over the sample size. It requires
no model of what the unseen types are. Exercise 14.3 checks it against the true new-type
probability of a Pitman–Yor process. The singletons are the visible edge of the unknown.

## The adjacent possible as an urn

Tria, Loreto, Servedio and Strogatz formalise Kauffman's adjacent possible. Drawing a colour
adds $\rho$ copies of it (reinforcement). Drawing a colour *for the first time* also adds
$\nu + 1$ colours that did not exist before. The space of possibilities expands because it was
explored. Discoveries grow as $D(t) \sim t^{\nu/\rho}$ for $\nu < \rho$ (Heaps' law) and
linearly for $\nu > \rho$, and frequencies follow Zipf's law. One mechanism yields both
regularities, and they are observed in text, Wikipedia edits and music listening.

## Growing awareness coherently

Karni and Vierø's reverse Bayesianism gives the consistency condition for an agent who
discovers a state it had not conceived: relative probabilities of the old states are
preserved, and mass is taken proportionally to fund the new one.

## Julia craft

`push!` on vectors is amortised constant time, so growing an urn to $10^6$ balls is cheap.
Linear regression in one line: `cov(x, y) / var(x)`.

## Where this frame is weaker

Every model here generates new *labels*, not new *kinds*. A Pitman–Yor "new type" is
exchangeable with every other and differs only in its index; the model knows in advance the
probability that something unprecedented occurs and the law of how it will behave. Kauffman's
own position is stronger: the adjacent possible of the biosphere cannot be prestated, so no
sample space, growing or not, can be written down. On that view these urns model the
*statistics* of novelty while missing what makes it novel. Related cautions: Good–Turing
assumes the sample is exchangeable draws from a fixed population, which fails exactly when the
process generating novelty is changing; and reverse Bayesianism says how to renormalise but
nothing about how much mass the new state deserves.

A useful test for any ABM that claims open-endedness: after the run, could the entire set of
"novel" outcomes have been enumerated from the code before it started? For every model in this
module the answer is yes.

## Push further

- Plot the rank-frequency curve of `triggering_urn` output and fit the Zipf exponent.
- Feed `good_turing` a stream whose novelty rate jumps halfway through. How long does the
  estimate take to notice?
- Give types structure: let each new type inherit a mutated copy of its "parent's" parameter.
  Does anything qualitatively new appear, or only a wider distribution?

## References

- Pitman and Yor (1997). *The two-parameter Poisson–Dirichlet distribution derived from a stable subordinator.* Annals of Probability 25.
- Good (1953). *The population frequencies of species and the estimation of population parameters.* Biometrika 40.
- Tria, Loreto, Servedio, Strogatz (2014). *The dynamics of correlated novelties.* Scientific Reports 4.
- Karni and Vierø (2013). *"Reverse Bayesianism": a choice-based theory of growing awareness.* American Economic Review 103.
- Kauffman (2000). *Investigations.* Oxford University Press.
- Longo, Montévil, Kauffman (2012). *No entailing laws, but enablement in the evolution of the biosphere.* GECCO Companion.
