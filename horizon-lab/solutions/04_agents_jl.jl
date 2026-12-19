# Module 04 · Agents.jl: the same models inside the framework
# Lesson: lessons/04_agents_jl.md      Check: check(4)
using Agents, Random, Statistics

# ── 4.1 A model with no space ───────────────────────────────────────────────
@agent struct Trader(NoSpaceAgent)
    wealth::Int
end

"""
    trade!(agent, model)

Agent step for the Boltzmann wealth model: if the agent has wealth, it gives one unit to
`random_agent(model)` (which may be itself).
"""
function trade!(agent, model)
    #>>
    agent.wealth == 0 && return
    other = random_agent(model)
    agent.wealth -= 1
    other.wealth += 1
    return
    #<<
end

"""
    wealth_model(; n=200, seed=1) -> StandardABM

A `StandardABM` of `Trader`s with no space, `agent_step! = trade!`, the scheduler
`Schedulers.Randomly()`, and `rng = Xoshiro(seed)`. Add `n` traders with wealth 1.
"""
function wealth_model(; n = 200, seed = 1)
    #>>
    model = StandardABM(Trader; agent_step! = trade!, rng = Xoshiro(seed), scheduler = Schedulers.Randomly())
    for _ in 1:n
        add_agent!(model; wealth = 1)
    end
    return model
    #<<
end

# ── 4.2 Collecting data ─────────────────────────────────────────────────────
"Gini coefficient of the traders' wealth (given; the same formula as module 2)."
function model_gini(model)
    x = sort!([a.wealth for a in allagents(model)])
    n, tot = length(x), sum(x)
    return tot == 0 ? 0.0 : 2 * sum(i * x[i] for i in 1:n) / (n * tot) - (n + 1) / n
end

"""
    gini_series(model, steps) -> Vector{Float64}

Run the model for `steps` steps with `run!`, collecting `model_gini` as model data at every
step. Return the column as a vector of length `steps + 1` (time 0 included).
"""
function gini_series(model, steps)
    #>>
    _, mdf = run!(model, steps; mdata = [model_gini])
    return mdf.model_gini
    #<<
end

# ── 4.3 A model on a grid ───────────────────────────────────────────────────
@agent struct Resident(GridAgent{2})
    group::Int
    happy::Bool = false
end

"""
    settle!(agent, model)

Schelling agent step. Count the neighbours (`nearby_agents`) in the same group; the agent is
happy when that count is at least `model.min_same`. An unhappy agent calls `move_agent_single!`.
"""
function settle!(agent, model)
    #>>
    same = 0
    for nb in nearby_agents(agent, model)
        same += (nb.group == agent.group)
    end
    agent.happy = same >= model.min_same
    agent.happy || move_agent_single!(agent, model)
    return
    #<<
end

"""
    schelling_model(; L=20, n=320, min_same=3, seed=1) -> StandardABM

`Resident`s on a non-periodic `GridSpaceSingle((L, L))` with Chebyshev metric (the default),
a model property `min_same`, `agent_step! = settle!`, a random scheduler and a seeded RNG.
Add `n` residents with `add_agent_single!`: the first half in group 1, the rest in group 2.
"""
function schelling_model(; L = 20, n = 320, min_same = 3, seed = 1)
    #>>
    space = GridSpaceSingle((L, L); periodic = false)
    model = StandardABM(Resident, space; agent_step! = settle!, properties = (min_same = min_same,),
        rng = Xoshiro(seed), scheduler = Schedulers.Randomly())
    for i in 1:n
        add_agent_single!(model; group = i <= n ÷ 2 ? 1 : 2)
    end
    return model
    #<<
end

"""
    happy_series(model, steps) -> Vector{Float64}

Fraction of happy residents at every step from 0 to `steps`, collected with agent data
`adata = [(:happy, mean)]`.
"""
function happy_series(model, steps)
    #>>
    adf, _ = run!(model, steps; adata = [(:happy, mean)])
    return adf.mean_happy
    #<<
end

# ── 4.4 An ensemble ─────────────────────────────────────────────────────────
"""
    final_ginis(seeds; n=200, steps=100) -> Vector{Float64}

One `wealth_model` per seed, each stepped `steps` times with `step!(model, steps)`;
return the final `model_gini` of each.
"""
function final_ginis(seeds; n = 200, steps = 100)
    #>>
    return map(seeds) do s
        m = wealth_model(; n, seed = s)
        step!(m, steps)
        model_gini(m)
    end
    #<<
end
