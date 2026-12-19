# Module 16 · Capstone: a market of ventures under novelty, ambiguity and multiplicative risk
# Lesson: lessons/16_capstone.md      Check: check(16)
#
# The checks below pin down a baseline model. The lesson then sets open investigations that
# have no checks: you state in advance what would confirm and what would refute your
# expectation, run the experiment, and write down what happened.
using Random, Statistics

"""
    py_pick(u, sizes, θ, σ) -> Int

Pitman–Yor choice driven by a supplied uniform number `u` ∈ [0, 1) instead of an RNG, so that
two simulations fed the same `u` make the same choice whenever their histories agree.
With K = length(sizes) and N = sum(sizes), scale `u` by θ + N. Return K + 1 (a new type) if the
scaled value is below θ + σK; otherwise walk through types 1…K with weights sizes[k] − σ.
"""
function py_pick(u, sizes, θ, σ)
    TODO()
end

"""
    simulate_market(rng; n=100, T=200, θ=2.0, σ=0.5, caution=zeros(n),
                    crowd=0.3, noise=0.2, qsd=0.15) -> (logw, choices, ntypes)

Every period, agents 1…n act in order. Agent i:

1. draws, in this order, `u1 = rand(rng)`, `u2 = rand(rng)`, `z1 = randn(rng)`, `z2 = randn(rng)`,
   `e = randn(rng)` — always five numbers, so the random stream never depends on behaviour;
2. gets two candidate venture types, `py_pick(u1, …)` and `py_pick(u2, …)`, from the market-wide
   visit counts `sizes`;
3. scores each candidate as (estimated return) − caution[i] / sqrt(visits + 1), where an unseen
   type has estimate 0 and 0 visits, and takes the first candidate unless the second scores
   strictly higher;
4. if the choice is new, the type is created with quality `qsd * z1` (if it was candidate 1) or
   `qsd * z2` (candidate 2);
5. earns the log-return  quality − crowd·(agents already in that type this period)/n + noise·e;
6. the type's visit count and running-mean return estimate are updated at once.

Return a NamedTuple: `logw` (T+1 × n log-wealth, first row zeros), `choices` (T × n type ids),
`ntypes` (length T+1, number of types in existence after each period, first entry 0).
"""
function simulate_market(rng; n = 100, T = 200, θ = 2.0, σ = 0.5, caution = zeros(n),
    crowd = 0.3, noise = 0.2, qsd = 0.15)
    TODO()
end

"""
    survival_curve(logw; floor=log(0.25)) -> Vector{Float64}

Fraction of agents, at each time, whose log-wealth has never yet fallen below `floor`.
Ruin is absorbing: an agent that recovers afterwards still counts as failed.
"""
function survival_curve(logw; floor = log(0.25))
    TODO()
end

"""
    spearman(a, b) -> Float64

Spearman rank correlation: the Pearson correlation of the ranks (assume no ties).
"""
function spearman(a, b)
    TODO()
end

"""
    rank_persistence(logw, t0, lag) -> Float64

Spearman correlation between the agents' log-wealth at row `t0` and at row `t0 + lag`: how much
of today's ranking survives `lag` periods.
"""
function rank_persistence(logw, t0, lag)
    TODO()
end

"""
    choice_divergence(a, b) -> Vector{Float64}

Twin experiment read-out. `a` and `b` are `choices` matrices from two runs. Return, per period,
the fraction of agents whose choice differs between the runs.
"""
function choice_divergence(a, b)
    TODO()
end
