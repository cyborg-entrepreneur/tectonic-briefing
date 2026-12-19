# 12 · Irreducibility and emergence

**Exercises:** `exercises/12_irreducibility_emergence.jl` · **Check:** `check(12)`

## A different kind of limit

Modules 6 to 9 limit prediction through error growth, noise and extremes. This one concerns a
limit that remains with a perfectly known deterministic rule and a perfectly known initial
state: there may be no way to obtain the state at time $t$ faster than performing the $t$
steps.

## Elementary cellular automata

A row of cells, each 0 or 1, updated from its own value and its two neighbours'. The eight
possible neighbourhoods and their outputs make an 8-bit rule number. Rule 90 draws a Sierpiński
triangle and has a closed form (binomial coefficients mod 2), so any cell at any time can be
computed directly. Rule 30 from a single live cell produces a centre column that passes
statistical tests of randomness, and no shortcut is known. Rule 110 is computationally
universal (Cook), so questions about its long-run behaviour are undecidable in general.

**Computational irreducibility** (Wolfram) names this situation: the system's evolution is
itself the fastest computation of its outcome. For an agent-based modeller the working
consequence is that simulation can be the *only* available derivation, not a substitute for a
missing analytical one.

## Measuring compressibility

Lempel–Ziv complexity counts the phrases needed to build a sequence by copying from its own
past. A periodic sequence needs a handful; a random one about $n/\log_2 n$. Exercise 12.2
shows rule 30's centre column is as incompressible, by this measure, as coin flips, although
its true algorithmic complexity is tiny (the rule and the number of steps). Statistical
compressors see randomness where there is a short program.

## Emergence, quantified one way

Hoel, Albantakis and Tononi define **effective information** of a transition matrix as the
mutual information between a uniformly randomised current state and the next state. It rises
with determinism and falls with degeneracy (many states leading to the same place). Grouping
micro states into macro states can *raise* it: in 12.4, seven micro states that shuffle among
themselves become one macro state that maps to itself, and the macro description carries 1 bit
against the micro's 0.54. They call this causal emergence.

## Where this frame is weaker

Both headline ideas have strong critics, and the criticisms are instructive.

- Irreducibility is defined informally and proved for almost nothing. Israeli and Goldenfeld
  showed that many irreducible automata, including some universal ones, become *predictable
  after coarse-graining*: you lose detail and gain a shortcut for what remains. Irreducibility
  of the micro state does not imply unpredictability of the quantities you care about.
- Effective information depends on intervening with a uniform distribution over micro states
  and on the modeller's choice of partition. The apparent macro advantage can be traced to
  that choice of intervention distribution rather than to anything the macro level does.
  Read 12.4 as a demonstration of what the measure rewards, and treat "the macro beats the
  micro" as a claim about a measure.

A deflationary reading that survives: a good macro variable is one whose own dynamics are
nearly closed and nearly deterministic. That is a useful design criterion for the summary
statistics of an ABM whether or not anything "emerges".

## Push further

- Coarse-grain rule 90 by blocks of two cells with XOR. Is the block dynamics again an
  elementary rule?
- Compare `lz76` on rule 30, on the digits of a `Xoshiro` stream, and on a rule 110 column.
- Build the transition matrix of a small Kauffman network (module 7) and search partitions for
  the one with the highest effective information.

## References

- Wolfram (2002). *A New Kind of Science.* (Chapter 12 for irreducibility.)
- Cook (2004). *Universality in elementary cellular automata.* Complex Systems 15.
- Israeli and Goldenfeld (2004). *Computational irreducibility and the predictability of complex physical systems.* Physical Review Letters 92.
- Lempel and Ziv (1976). *On the complexity of finite sequences.* IEEE Transactions on Information Theory 22.
- Hoel, Albantakis, Tononi (2013). *Quantifying causal emergence shows that macro can beat micro.* PNAS 110.
- Rosas et al. (2020). *Reconciling emergences: an information-theoretic approach to identify causal emergence in multivariate data.* PLoS Computational Biology 16.
