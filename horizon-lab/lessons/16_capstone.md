# 16 · Capstone: a market of ventures

**Exercises:** `exercises/16_capstone.jl` · **Check:** `check(16)`

## The model

Agents repeatedly choose a venture type. Candidate types arrive by a Pitman–Yor rule over the
market's history (module 14), so there is always some chance that a candidate is a type nobody
has tried. Each agent compares two candidates by estimated return minus a penalty
`caution / sqrt(visits + 1)`: an ambiguity discount that shrinks as evidence accumulates
(module 13). Returns are log-additive, hence wealth is multiplicative (module 8), reduced by
crowding within a period. Every agent draws exactly five random numbers per period whatever it
does, so two runs with the same seed are comparable draw for draw (modules 5 and 7).

The five checked exercises build the simulator and three read-outs: survival with absorbing
ruin, rank persistence, and twin divergence.

## Investigations

These have no checks. For each one, **before running anything**, write down in a comment:
what you expect, what result would confirm it, what result would refute it, and how many
seeds you will use. Then run it and record what happened, including when you were wrong.
The discipline matters more than the result: an ABM will show you a pattern for any story
you bring to it.

1. **Predictability horizon.** Make one agent in a hundred cautious and compare with the
   baseline under common random numbers. How fast does `choice_divergence` grow, and where
   does it saturate? Is there a regime of parameters in which the perturbation heals? Relate
   what you find to the ordered and chaotic regimes of module 7. *Rival account to rule out:*
   divergence reflects only relabelling of types created in a different order.
2. **What is predictable when trajectories are not?** Across 200 seeds, which aggregate
   quantities (number of types, Gini of wealth, survival at T) have narrow distributions?
   Apply `variance_decomposition` from module 5 with `σ` or `crowd` as the uncertain
   parameter. Is the remaining uncertainty mostly epistemic or mostly aleatory?
3. **Is caution protective?** Compare all-bold, all-cautious and mixed markets on median
   final wealth and on survival. A market composed entirely of cautious agents can lock in
   early on a poor type. Is the cautious agent's fate a property of the agent or of the
   composition of the market? What would count against a lock-in explanation?
4. **Ensemble against time.** Compute the growth rate of mean wealth and the mean of individual
   growth rates. How far apart are they, and how does the gap move with `noise`?
5. **Tails.** Apply `hill` and `max_to_sum` to final wealth. Is there a power-law tail, or is
   this a lognormal that looks like one over the range you can see?
6. **Proposed novelty against adopted novelty.** The Pitman–Yor rule proposes new types at a
   known rate; agents adopt far fewer. Measure both. Does `good_turing` applied to the choice
   stream estimate the adoption rate of new types?
7. **Sensitivity.** Sobol indices for (θ, σ, crowd, noise, caution) on survival at T. Which
   parameters matter only through interactions?
8. **A structural rival.** Change one mechanism, not one parameter: let agents observe the
   wealthiest agent's last choice as a third candidate. Which of your findings from 1 to 7
   survive? Findings that hold across structurally different models are the only ones worth
   carrying outside the simulation.

## What this model cannot show

Every venture type here is drawn from one distribution fixed in advance, so the model contains
risk and ambiguity and no genuine novelty in the sense of lesson 14's deflationary section.
Agents never revise how they evaluate. There are no prices, no capital constraints, no entry
or exit. Those are the places to extend it, and each extension is a claim that should come
with its own confirming and refuting observations.

## Where to go next

- **Dynamics:** `DynamicalSystems.jl` (Lyapunov spectra, entropies, recurrence analysis), with
  Datseris and Parlitz's textbook.
- **Calibration and UQ:** `GlobalSensitivity.jl`, `ApproxBayes.jl`, `Turing.jl`.
- **Performance:** `StaticArrays.jl`, `BenchmarkTools.jl`, and the `container = StructVector`
  option introduced in Agents.jl 7.
- **Learning agents:** the `ReinforcementLearningABM` model type in Agents.jl 7 (marked
  experimental by its authors).
