# Module 08 · Non-ergodicity: when the average outcome is nobody's outcome
# Lesson: lessons/08_ergodicity.md      Check: check(8)
using Random, Statistics

# The gamble: each round wealth is multiplied by `up` with probability `p`, else by `down`.

"""
    ensemble_growth(up, down, p) -> Float64

Growth rate of the expectation: log E[multiplier].
"""
function ensemble_growth(up, down, p)
    TODO()
end

"""
    time_growth(up, down, p) -> Float64

Growth rate of a single trajectory in the long run: E[log multiplier].
"""
function time_growth(up, down, p)
    TODO()
end

"""
    log_wealth_path(rng, T; up=1.5, down=0.6, p=0.5) -> Vector{Float64}

Log-wealth at times 0…T for one player starting from wealth 1 (so the first entry is 0.0).
Work in logs throughout; raw wealth under- and overflows long before T = 10⁵.
"""
function log_wealth_path(rng, T; up = 1.5, down = 0.6, p = 0.5)
    TODO()
end

"""
    logmeanexp(x) -> Float64

log(mean(exp.(x))) computed stably: subtract the maximum before exponentiating.
"""
function logmeanexp(x)
    TODO()
end

"""
    finite_ensemble_growth(rng, N, T; kwargs...) -> Float64

Simulate `N` independent players for `T` rounds and return (1/T)·log of their *average*
final wealth. As N → ∞ at fixed T this is the ensemble rate; as T → ∞ at fixed N it is the time rate.
"""
function finite_ensemble_growth(rng, N, T; kwargs...)
    TODO()
end

"""
    kelly_growth(f, p, b) -> Float64

Time-average growth rate when staking a fraction `f` of wealth each round on a bet that pays
`b` per unit staked with probability `p` and loses the stake otherwise.
"""
function kelly_growth(f, p, b)
    TODO()
end

"""
    kelly_fraction(p, b) -> Float64

The stake that maximises `kelly_growth`: f* = p − (1 − p)/b.
"""
function kelly_fraction(p, b)
    TODO()
end

"""
    pooled_growth(rng, N, T; up=1.5, down=0.6, p=0.5) -> Float64

`N` players each take the gamble, then pool and split the proceeds equally, every round.
The common per-round multiplier is the mean of N independent multipliers. Return the realised
time-average growth rate of the pooled wealth, (1/T)·Σ log(multiplier).
"""
function pooled_growth(rng, N, T; up = 1.5, down = 0.6, p = 0.5)
    TODO()
end
