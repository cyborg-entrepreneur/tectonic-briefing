# Module 10 · Information: entropy rate, stored structure, and directed influence
# Lesson: lessons/10_information.md      Check: check(10)
using Random, Statistics

"""
    shannon(p) -> Float64

Shannon entropy in bits of a probability vector, with the convention 0·log 0 = 0.
"""
function shannon(p)
    TODO()
end

"""
    frequencies(items) -> Vector{Float64}

Relative frequencies of the distinct values in an iterable (order does not matter).
"""
function frequencies(items)
    TODO()
end

"""
    block_entropy(s, L) -> Float64

Plug-in entropy (bits) of the length-`L` words of the sequence `s`, using all overlapping
windows. Defined as 0.0 for L = 0.
"""
function block_entropy(s, L)
    TODO()
end

"""
    entropy_rate(s, L) -> Float64

Estimate h = H(L) − H(L−1): the uncertainty about the next symbol given the previous L−1.
"""
function entropy_rate(s, L)
    TODO()
end

"""
    excess_entropy(s, L) -> Float64

Estimate E = H(L) − L·h with h = `entropy_rate(s, L)`: the information the past carries about
the future, i.e. the part of the apparent randomness that is in fact structure.
"""
function excess_entropy(s, L)
    TODO()
end

"""
    golden_mean(rng, n) -> Vector{Int}

The golden-mean process: after a 1 the next symbol is 0; after a 0 it is 0 or 1 with equal
probability. Start as if the previous symbol had been 0.
"""
function golden_mean(rng, n)
    TODO()
end

"""
    permutation_entropy(x, m) -> Float64

Bandt–Pompe permutation entropy, normalised to [0, 1]: the entropy of the ordinal patterns
(`sortperm`) of all windows of length `m`, divided by log2(m!).
"""
function permutation_entropy(x, m)
    TODO()
end

"""
    transfer_entropy(x, y) -> Float64

Transfer entropy X → Y in bits with history length 1, for discrete series of equal length:
TE = Σ p(y′, y, x) · log2[ p(y′ | y, x) / p(y′ | y) ], where y′ = yₜ₊₁, y = yₜ, x = xₜ.
Equivalently H(y′, y) − H(y) − H(y′, y, x) + H(y, x).
"""
function transfer_entropy(x, y)
    TODO()
end
