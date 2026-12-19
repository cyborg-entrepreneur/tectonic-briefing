# 07 · Damage spreading: order, chaos and the critical line

**Exercises:** `exercises/07_damage_spreading.jl` · **Check:** `check(7)`

## From Lyapunov exponents to discrete systems

An agent-based model has no derivative to average. The discrete analogue of sensitive
dependence is a twin experiment: copy the system, change one element, run both copies under
identical rules and identical randomness, and watch the Hamming distance between them. If the
"damage" dies out, the system forgets perturbations. If it grows to a finite fraction, the
system is chaotic in the only sense available to it.

## Kauffman networks

$N$ Boolean nodes; each reads $K$ randomly chosen nodes through a random truth table. This is
the simplest family in which the ordered and chaotic regimes can be dialled.

Derrida and Pomeau's annealed approximation: if two copies differ in a fraction $d$ of nodes,
a given node sees a difference in at least one input with probability $1-(1-d)^K$, and then
its two outputs, being independent coin flips, differ with probability $\tfrac12$. So

$$d_{t+1} = \frac{1 - (1 - d_t)^K}{2}, \qquad \left.\frac{\mathrm{d}d_{t+1}}{\mathrm{d}d_t}\right|_{0} = \frac{K}{2}.$$

The slope at the origin is the discrete Lyapunov multiplier. For $K < 2$ damage shrinks; for
$K > 2$ it grows to a non-zero fixed point; $K = 2$ is critical. With biased truth tables
(probability $p$ of output 1) the critical condition generalises to $2p(1-p)K = 1$.

## What the checks will show you

The one-step theory matches simulation closely (7.3). Long-run damage in the chaotic regime
sits near the map's fixed point (7.4). And a single flipped bit sometimes dies out even when
$K = 4$: early damage is a branching process and branching processes can go extinct by chance.
The regime describes the ensemble, not each perturbation.

## Julia craft

`BitVector` and `BitMatrix` pack 64 Booleans per word. `a .⊻ b` followed by `count` is the
idiomatic Hamming distance. Shifts build the table index: `idx |= Int(bit) << (k - 1)`.

## Where this frame is weaker

The "edge of chaos" as the place where computation, adaptability or life must reside is a
conjecture with a contested record. Mitchell, Hraber and Crutchfield could not reproduce the
original evidence for cellular automata. Real regulatory networks are not random: canalising
functions and structured wiring keep them ordered at connectivities where the random theory
predicts chaos. And in stochastic ABMs the damage measure depends on how the two copies share
randomness, which is a choice the analyst makes. Report it.

## Push further

- Implement biased tables and trace the critical line $2p(1-p)K = 1$.
- Run the twin experiment on your Schelling model from module 3, with both copies fed the same
  RNG stream. What fraction of cells differ after 50 sweeps?
- Estimate the probability that a single flip dies out for $K = 3, 4, 5$ and compare with the
  extinction probability of a Poisson branching process with mean $K/2$.

## References

- Kauffman (1969). *Metabolic stability and epigenesis in randomly constructed genetic nets.* Journal of Theoretical Biology 22.
- Derrida and Pomeau (1986). *Random networks of automata: a simple annealed approximation.* Europhysics Letters 1.
- Mitchell, Hraber, Crutchfield (1993). *Revisiting the edge of chaos.* Complex Systems 7.
- Aldana, Coppersmith, Kadanoff (2003). *Boolean dynamics with random couplings.* In *Perspectives and Problems in Nonlinear Science*, Springer.
