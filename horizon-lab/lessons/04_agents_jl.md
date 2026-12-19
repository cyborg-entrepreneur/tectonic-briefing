# 04 · Agents.jl

**Exercises:** `exercises/04_agents_jl.jl` · **Check:** `check(4)`

Written against Agents.jl 7 (also valid for 6.2).

## The mapping from module 3

| by hand | Agents.jl |
|---|---|
| a struct or a matrix cell | `@agent struct Name(GridAgent{2}) ... end` |
| the matrix and its wrap rule | a space: `GridSpaceSingle((L, L); periodic = false)`, or none |
| your loop over a shuffled order | `scheduler = Schedulers.Randomly()` |
| your rule | `agent_step!(agent, model)` and optionally `model_step!(model)` |
| globals such as `tol` | `properties = (min_same = 3,)`, read as `model.min_same` |
| the RNG argument | `rng = Xoshiro(seed)`, read as `abmrng(model)` |
| your history vector | `run!(model, n; adata = [...], mdata = [...])` returns two DataFrames |

## The API you will use most

- `@agent struct Trader(NoSpaceAgent) wealth::Int end` adds the mandatory `id` (and `pos` for
  spatial agents) for you. Fields may have defaults.
- `StandardABM(AgentType, space; agent_step!, model_step!, properties, scheduler, rng)`.
- `add_agent!(model; wealth = 1)` and, on single-occupancy grids, `add_agent_single!`.
- `nearby_agents(agent, model, r = 1)`, `random_agent(model)`, `allagents(model)`,
  `move_agent_single!(agent, model)`, `remove_agent!`.
- `step!(model, n)` advances; `abmtime(model)` reads the clock.
- `adata = [(:happy, mean)]` collects an aggregated agent field as column `mean_happy`;
  `mdata = [f]` calls `f(model)` each step and names the column after `f`.

## What the framework decides for you

`Schedulers.Randomly()` is random sequential activation, as in module 3. The default scheduler
is `Schedulers.fastest`, which activates in storage order. The default grid metric is
Chebyshev (8 neighbours). Each default is a modelling choice. Check 4.3 notes one consequence
of data collection order: at time 0 nobody has been evaluated, so the happy fraction is 0.

## Where this frame is weaker

A framework buys correctness of the plumbing and costs some control. Three cases where
hand-rolled code still wins: models whose state is naturally a few dense arrays (module 3 is
faster as a bare matrix), models with event-driven time where `EventQueueABM` does not fit, and
models you need to differentiate or run on a GPU. The reverse risk is larger in practice:
hand-rolled schedulers and neighbour searches are where silent bugs live.

## Push further

- Give `Trader` a `saving::Float64` field and let it keep that fraction of each unit it would
  give. How does the Gini respond?
- Mixed agent types: read the Agents.jl tutorial section on `@multiagent` and return to the
  mixed-population problem from lesson 1.
- Use `paramscan` to sweep `min_same` over `1:6` and collect the final happy fraction.

## References

- Datseris, Vahdati, DuBois (2022). *Agents.jl: a performant and feature-full agent-based modeling software of minimal code complexity.* SIMULATION.
- Agents.jl documentation, tutorial and API pages.
