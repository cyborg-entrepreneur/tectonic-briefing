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
    #>>
    return BooleanNetwork(rand(rng, 1:N, N, K), bitrand(rng, N, 2^K))
    #<<
end

"""
    update(net, state::BitVector) -> BitVector

Synchronous update. For node `i`, form the integer whose binary digits are the input values
(first input is the least significant bit) and read column `index + 1` of its truth table.
"""
function update(net::BooleanNetwork, state::BitVector)
    #>>
    N, K = size(net.inputs)
    new = falses(N)
    for i in 1:N
        idx = 0
        for k in 1:K
            idx |= Int(state[net.inputs[i, k]]) << (k - 1)
        end
        new[i] = net.tables[i, idx+1]
    end
    return new
    #<<
end

"""
    hamming(a, b) -> Float64

Fraction of positions at which two Boolean vectors differ.
"""
function hamming(a, b)
    #>>
    return count(a .⊻ b) / length(a)
    #<<
end

"""
    derrida_map(d, K) -> Float64

Annealed approximation for unbiased tables: a node's inputs differ between the two copies with
probability 1 − (1 − d)^K, and then its outputs differ with probability 1/2.
"""
function derrida_map(d, K)
    #>>
    return (1 - (1 - d)^K) / 2
    #<<
end

"""
    derrida_empirical(rng, N, K, d; trials=20) -> Float64

For each trial: a fresh network, a random state, a copy with `round(Int, d*N)` distinct
randomly chosen bits flipped; update both once. Return the mean Hamming distance after the update.
"""
function derrida_empirical(rng, N, K, d; trials = 20)
    #>>
    m = round(Int, d * N)
    tot = 0.0
    for _ in 1:trials
        net = random_network(rng, N, K)
        a = bitrand(rng, N)
        b = copy(a)
        for i in randperm(rng, N)[1:m]
            b[i] = !b[i]
        end
        tot += hamming(update(net, a), update(net, b))
    end
    return tot / trials
    #<<
end

"""
    damage_trajectory(rng, N, K; steps=60, flips=1) -> Vector{Float64}

One network, one random state, one copy with `flips` bits flipped. Return the Hamming distance
at times 0, 1, …, `steps`.
"""
function damage_trajectory(rng, N, K; steps = 60, flips = 1)
    #>>
    net = random_network(rng, N, K)
    a = bitrand(rng, N)
    b = copy(a)
    for i in randperm(rng, N)[1:flips]
        b[i] = !b[i]
    end
    d = [hamming(a, b)]
    for _ in 1:steps
        a = update(net, a)
        b = update(net, b)
        push!(d, hamming(a, b))
    end
    return d
    #<<
end

"""
    derrida_fixed_point(K; iters=10_000) -> Float64

Iterate `derrida_map` from d = 0.5. This is the long-run damage the annealed theory predicts.
"""
function derrida_fixed_point(K; iters = 10_000)
    #>>
    d = 0.5
    for _ in 1:iters
        d = derrida_map(d, K)
    end
    return d
    #<<
end
