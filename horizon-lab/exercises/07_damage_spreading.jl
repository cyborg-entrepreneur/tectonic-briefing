# Module 07 · Damage spreading: order, chaos and the critical line in random Boolean networks
# Lesson: lessons/07_damage_spreading.md      Check: check(7)
using Random, Statistics

"""
A Kauffman network. Node `i` reads the nodes `inputs[i, 1:K]` and looks its next value up in
row `i` of `tables`, a truth table with `2^K` columns.
"""
struct BooleanNetwork
    inputs::Matrix{Int}     # N × K
    tables::BitMatrix       # N × 2^K
end

"""
    random_network(rng, N, K) -> BooleanNetwork

Each node gets `K` inputs drawn uniformly from `1:N` (repeats allowed) and a truth table of
independent fair coin flips.
"""
function random_network(rng, N, K)
    TODO()
end

"""
    update(net, state::BitVector) -> BitVector

Synchronous update. For node `i`, form the integer whose binary digits are the input values
(first input is the least significant bit) and read column `index + 1` of its truth table.
"""
function update(net::BooleanNetwork, state::BitVector)
    TODO()
end

"""
    hamming(a, b) -> Float64

Fraction of positions at which two Boolean vectors differ.
"""
function hamming(a, b)
    TODO()
end

"""
    derrida_map(d, K) -> Float64

Annealed approximation for unbiased tables: a node's inputs differ between the two copies with
probability 1 − (1 − d)^K, and then its outputs differ with probability 1/2.
"""
function derrida_map(d, K)
    TODO()
end

"""
    derrida_empirical(rng, N, K, d; trials=20) -> Float64

For each trial: a fresh network, a random state, a copy with `round(Int, d*N)` distinct
randomly chosen bits flipped; update both once. Return the mean Hamming distance after the update.
"""
function derrida_empirical(rng, N, K, d; trials = 20)
    TODO()
end

"""
    damage_trajectory(rng, N, K; steps=60, flips=1) -> Vector{Float64}

One network, one random state, one copy with `flips` bits flipped. Return the Hamming distance
at times 0, 1, …, `steps`.
"""
function damage_trajectory(rng, N, K; steps = 60, flips = 1)
    TODO()
end

"""
    derrida_fixed_point(K; iters=10_000) -> Float64

Iterate `derrida_map` from d = 0.5. This is the long-run damage the annealed theory predicts.
"""
function derrida_fixed_point(K; iters = 10_000)
    TODO()
end
