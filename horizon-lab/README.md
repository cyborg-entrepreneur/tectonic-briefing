# HorizonLab

A test-driven training ground for two things at once: writing agent-based models in Julia by
hand, and the mathematics of uncertainty and the limits of predictability in complex systems.

Sixteen modules, 75 exercises. Each module has a lesson (theory, the Julia technique it needs,
the strongest objections to the theory, extensions, references), an exercise file of functions
to implement, automatic checks, a hint for every exercise, and a reference solution.

## Setup

Requires Julia 1.10 or later.

```
cd horizon-lab
julia --project -e 'using Pkg; Pkg.instantiate()'
```

## The loop

Keep one REPL open (`julia --project --threads=auto`) and an editor beside it:

```julia
using HorizonLab
status()        # progress across all modules
lesson(6)       # read lessons/06_lyapunov.md (it also renders on GitHub and in editor previews)
# ... edit exercises/06_lyapunov.jl, replacing each TODO() ...
check(6)        # re-reads your file every time; no restart needed
hint(6, 3)      # a nudge for exercise 6.3
reset!(6)       # start the module again (your file is copied to exercises/.backup/ first)
```

The same commands exist on the command line: `julia --project bin/horizon.jl check 6`.

Reference solutions are in `solutions/`. An attempt that fails for twenty minutes teaches more
than a solution read after two.

## Curriculum

| | Module | What you build | The idea |
|---|---|---|---|
| **Julia craft** | | | |
| 01 | Types and dispatch | strategy hierarchy, parametric agents, a game as a method table | behaviour selected by types |
| 02 | Performance and randomness | allocation-free kernels, seeded simulation | type stability; the RNG is an argument |
| 03 | An ABM from scratch | Schelling on a torus, no framework | state, activation, perception, timing |
| 04 | Agents.jl | the same models in Agents.jl 7 | what a framework decides for you |
| 05 | Ensembles | bootstrap, common random numbers, threads | epistemic against aleatory variance |
| **Limits of predictability** | | | |
| 06 | Sensitive dependence | Lyapunov exponents, RK4, Benettin's method | the horizon grows with the log of precision |
| 07 | Damage spreading | Kauffman networks, the Derrida map | chaos for discrete systems; the critical line |
| 08 | Non-ergodicity | multiplicative growth, Kelly, pooling | time averages differ from ensemble averages |
| 09 | Heavy tails | Hill estimator, Kesten process, sandpile | when moments do not exist |
| 10 | Information | entropy rate, excess entropy, transfer entropy | randomness and memory are separate quantities |
| 11 | Tipping points | cascades, folds, hysteresis, early warning | abrupt change and what can be seen in advance |
| 12 | Irreducibility and emergence | cellular automata, Lempel–Ziv, effective information | no shortcut; macro scales |
| **Uncertainty beyond probability** | | | |
| 13 | Imprecise probability | credal sets, maxmin, Dempster–Shafer | deciding without a single prior |
| 14 | Novelty | Pitman–Yor, Good–Turing, urn with triggering | probability for outcomes not yet listed |
| 15 | UQ for simulation models | Sobol indices, ABC, conformal prediction, sloppiness | what a model does and does not pin down |
| **Synthesis** | | | |
| 16 | Capstone | a market of ventures under novelty and ambiguity | eight open investigations |

Modules 1 to 5 are prerequisites for the rest. After that the order is flexible, except that
7 follows 6 and the capstone uses 5, 7, 8, 13 and 14.

## How the lessons are written

Each lesson states the theory at full strength and then gives a section called *Where this
frame is weaker*: the best available objections, with references. Several of the ideas taught
here (ergodicity economics, the edge of chaos, early-warning signals, causal emergence, power
laws) are contested, and the course treats the dispute as part of the content.

## Layout

```
lessons/     the theory for each module
exercises/   your working files (generated from solutions/, bodies replaced by TODO())
checks/      what check(n) runs
solutions/   reference implementations
src/         the harness
bin/         command-line front end
test/        runs every check against the reference solutions
```

Maintainers: `julia --project bin/horizon.jl verify` confirms every reference solution passes.
Exercise files are derived from the solutions: the region between a `#>>` line and a `#<<`
line becomes `TODO()`.
