# 03 · An agent-based model from scratch

**Exercises:** `exercises/03_abm_from_scratch.jl` · **Check:** `check(3)`

## Why build one without a framework

A framework hides four decisions that every ABM makes: how state is stored, who acts in what
order, what an agent can see, and when the world is updated. Write them once by hand and you
will know what Agents.jl is doing for you in module 4, and where your results depend on a
default you never chose.

## The model

Schelling's segregation model. Cells of a torus are empty or hold an agent of one of two
groups. An agent is content when at least a fraction `tol` of its occupied neighbours share its
group; otherwise it moves to a random empty cell. With `tol = 3/8`, agents who would be happy
as a local minority end up in neighbourhoods that are more than 70% their own kind.

## The four decisions, made explicit

1. **State.** A `Matrix{Int}`. There are no agent objects at all; an agent is a non-zero cell.
   This "struct of arrays" layout is the fastest representation when agents are homogeneous.
2. **Activation.** Random sequential: a fresh random order every sweep. Fixed order produces
   artefacts (drift toward one corner); fully synchronous update needs conflict resolution when
   two agents choose the same cell.
3. **Perception.** The Moore neighbourhood with periodic wrap. `mod1(i + di, L)` is the idiom.
4. **Update timing.** Asynchronous: each move is visible to the next agent in the same sweep.

## The macro outcome is not in the micro rule

The segregation index is a property of the configuration. No agent wants it and no line of the
rule mentions it. This is the standard first example of emergence, and it is also the standard
first example of a *weak* form: the outcome is fully derivable from the rule by running it.
Module 12 asks when anything stronger can be said.

## Where this frame is weaker

Schelling's result is robust to many details but not all. It depends on agents being unable to
express a preference *for* mixing, and on moves being costless. Empirical work on residential
segregation assigns most of the pattern to institutions, prices and discrimination. Treat the
model as an existence proof that mild preferences suffice, not as evidence that they are the
cause.

## Push further

- Replace random sequential activation with a fixed row-major order. Does the final index
  change? Does the path?
- Add a third state: agents who are unhappy when their neighbourhood is *too* homogeneous.
- Plot a grid in the terminal: `using UnicodePlots; heatmap(grid)`.

## References

- Schelling (1971). *Dynamic models of segregation.* Journal of Mathematical Sociology 1.
- Epstein and Axtell (1996). *Growing Artificial Societies.* MIT Press.
