# Module 02 · Performance and randomness: allocations, stability, seeds
# Lesson: lessons/02_performance_rng.md      Check: check(2)
using Random, Statistics

# ── 2.1 Type stability ──────────────────────────────────────────────────────
"This version is type-unstable for Float inputs: `acc` starts life as an `Int` and then changes type."
function unstable_mean(xs)
    acc = 0
    for x in xs
        acc += x
    end
    return acc / length(xs)
end

"""
    stable_mean(xs::AbstractVector{T}) -> T

The same computation, but the accumulator has the element type from the first line, and the
result has the element type too (a `Vector{Float32}` gives a `Float32`).
"""
function stable_mean(xs::AbstractVector{T}) where {T<:AbstractFloat}
    #>>
    acc = zero(T)
    for x in xs
        acc += x
    end
    return acc / T(length(xs))
    #<<
end

# ── 2.2 An in-place kernel that does not allocate ───────────────────────────
"""
    exchange!(w::Vector{Int}, rng, n_trades) -> w

The Boltzmann wealth kernel. Repeat `n_trades` times: draw a giver `i` and a receiver `j`
uniformly (they may coincide); if `w[i] > 0`, move one unit from `i` to `j`.
Mutate `w` in place and allocate nothing.
"""
function exchange!(w::Vector{Int}, rng, n_trades)
    #>>
    n = length(w)
    for _ in 1:n_trades
        i = rand(rng, 1:n)
        j = rand(rng, 1:n)
        if w[i] > 0
            w[i] -= 1
            w[j] += 1
        end
    end
    return w
    #<<
end

# ── 2.3 The Gini coefficient ────────────────────────────────────────────────
"""
    gini(w) -> Float64

Gini coefficient of non-negative values, via the sorted formula
`G = 2 Σ i·x₍ᵢ₎ / (n Σ x) − (n + 1)/n`. Return 0.0 when the total is zero.
"""
function gini(w)
    #>>
    x = sort(w)
    n = length(x)
    tot = sum(x)
    tot == 0 && return 0.0
    return 2 * sum(i * x[i] for i in 1:n) / (n * tot) - (n + 1) / n
    #<<
end

# ── 2.4 Reproducibility: the RNG is an argument, never a global ─────────────
"""
    simulate(seed; n=200, sweeps=50) -> Vector{Int}

Start `n` agents with one unit each, run `sweeps * n` trades with `exchange!`, return the wealth
vector. All randomness comes from `Xoshiro(seed)`; the global RNG is never touched.
"""
function simulate(seed; n = 200, sweeps = 50)
    #>>
    rng = Xoshiro(seed)
    w = ones(Int, n)
    exchange!(w, rng, sweeps * n)
    return w
    #<<
end

"""
    replicate_seeds(master, k) -> Vector{UInt64}

`k` replicate seeds derived deterministically from one master seed
(draw them from an RNG seeded with `master`).
"""
function replicate_seeds(master, k)
    #>>
    return rand(Xoshiro(master), UInt64, k)
    #<<
end
