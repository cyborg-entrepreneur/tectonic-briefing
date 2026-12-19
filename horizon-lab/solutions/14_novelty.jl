# Module 14 · Novelty: probability for outcomes that are not on the list yet
# Lesson: lessons/14_novelty.md      Check: check(14)
using Random, Statistics

"""
    pitman_yor(rng, n, θ; σ=0.0) -> Vector{Int}

Sequential sampling from the Pitman–Yor process (σ = 0 is the Chinese restaurant process).
With i−1 items already drawn into K types of sizes n₁…n_K, item i founds a new type, labelled
K+1, with probability (θ + σ·K)/(θ + i − 1), and otherwise joins type k with probability
(n_k − σ)/(θ + i − 1). Return the type label of every item.
"""
function pitman_yor(rng, n, θ; σ = 0.0)
    #>>
    labels = Vector{Int}(undef, n)
    sizes = Int[]
    for i in 1:n
        K = length(sizes)
        u = rand(rng) * (θ + i - 1)
        if u < θ + σ * K
            push!(sizes, 1)
            labels[i] = K + 1
        else
            u -= θ + σ * K
            k = 1
            while k < K && u >= sizes[k] - σ
                u -= sizes[k] - σ
                k += 1
            end
            sizes[k] += 1
            labels[i] = k
        end
    end
    return labels
    #<<
end

"""
    distinct_curve(seq) -> Vector{Int}

D(t): the number of distinct values among the first t elements, for every t.
"""
function distinct_curve(seq)
    #>>
    seen = Set{eltype(seq)}()
    out = Vector{Int}(undef, length(seq))
    for (t, v) in enumerate(seq)
        push!(seen, v)
        out[t] = length(seen)
    end
    return out
    #<<
end

"""
    good_turing(seq) -> Float64

Good–Turing estimate of the missing mass, the probability that the next draw is a type never
seen before: the number of types seen exactly once, divided by the sample size.
"""
function good_turing(seq)
    #>>
    counts = Dict{eltype(seq),Int}()
    for v in seq
        counts[v] = get(counts, v, 0) + 1
    end
    return count(==(1), values(counts)) / length(seq)
    #<<
end

"""
    heaps_exponent(seq; tmin=100) -> Float64

Slope of the least-squares line of log D(t) on log t for t ≥ `tmin`: the Heaps exponent β in
D(t) ∝ t^β.
"""
function heaps_exponent(seq; tmin = 100)
    #>>
    D = distinct_curve(seq)
    ts = tmin:length(seq)
    x = log.(ts)
    y = log.(D[ts])
    return cov(x, y) / var(x)
    #<<
end

"""
    triggering_urn(rng, T; ρ=4, ν=2, n0=3) -> Vector{Int}

The urn with triggering of Tria, Loreto, Servedio and Strogatz. The urn starts with one ball of
each of `n0` colours, 1…n0. At each of `T` steps: draw a ball uniformly, record its colour, and
add `ρ` more balls of that colour (reinforcement). If that colour had never been drawn before,
also add one ball each of `ν + 1` brand-new colours (the adjacent possible expands).
Return the sequence of drawn colours.
"""
function triggering_urn(rng, T; ρ = 4, ν = 2, n0 = 3)
    #>>
    urn = collect(1:n0)
    ncolors = n0
    drawn = falses(n0)
    seq = Vector{Int}(undef, T)
    for t in 1:T
        c = urn[rand(rng, eachindex(urn))]
        seq[t] = c
        for _ in 1:ρ
            push!(urn, c)
        end
        if !drawn[c]
            drawn[c] = true
            for _ in 1:(ν+1)
                ncolors += 1
                push!(urn, ncolors)
                push!(drawn, false)
            end
        end
    end
    return seq
    #<<
end

"""
    extend_awareness(p, q_new) -> Vector{Float64}

Reverse Bayesianism (Karni and Vierø). A previously unconceived state is discovered and given
probability `q_new`. Return the distribution over the old states followed by the new one, in
which the *relative* probabilities of the old states are unchanged.
"""
function extend_awareness(p, q_new)
    #>>
    return vcat((1 - q_new) .* p, q_new)
    #<<
end
