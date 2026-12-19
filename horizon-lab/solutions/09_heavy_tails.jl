# Module 09 · Heavy tails: when the largest event is the sum
# Lesson: lessons/09_heavy_tails.md      Check: check(9)
using Random, Statistics

"""
    rand_pareto(rng, α, n; xmin=1.0) -> Vector{Float64}

`n` draws with P(X > x) = (xmin/x)^α for x ≥ xmin, by inverting the survival function.
"""
function rand_pareto(rng, α, n; xmin = 1.0)
    #>>
    return [xmin * (1 - rand(rng))^(-1 / α) for _ in 1:n]
    #<<
end

"""
    hill(x, k) -> Float64

Hill estimator of the tail exponent α from the `k` largest observations:
with order statistics x₍₁₎ ≥ x₍₂₎ ≥ …, α̂ = k / Σᵢ₌₁ᵏ log(x₍ᵢ₎ / x₍ₖ₊₁₎).
"""
function hill(x, k)
    #>>
    s = sort(x; rev = true)
    return k / sum(log(s[i] / s[k+1]) for i in 1:k)
    #<<
end

"""
    max_to_sum(x, p) -> Vector{Float64}

Running ratio Rₙ = max(|x₁|ᵖ,…,|xₙ|ᵖ) / (|x₁|ᵖ + … + |xₙ|ᵖ) for n = 1…length(x).
It tends to 0 exactly when the p-th moment is finite.
"""
function max_to_sum(x, p)
    #>>
    out = similar(x, Float64)
    m = s = 0.0
    for (n, v) in enumerate(x)
        a = abs(v)^p
        m = max(m, a)
        s += a
        out[n] = m / s
    end
    return out
    #<<
end

"""
    kesten_exponent(μ, σ) -> Float64

For the recursion xₜ₊₁ = aₜ·xₜ + b with log aₜ ~ Normal(μ, σ²) and μ < 0, the stationary law
has a power-law tail whose exponent κ solves E[a^κ] = 1. Solve it in closed form.
"""
function kesten_exponent(μ, σ)
    #>>
    return -2μ / σ^2
    #<<
end

"""
    kesten(rng, T; μ=-0.1, σ=sqrt(0.2), b=1.0, x0=1.0) -> Vector{Float64}

Simulate the recursion for `T` steps and return x₁…x_T.
"""
function kesten(rng, T; μ = -0.1, σ = sqrt(0.2), b = 1.0, x0 = 1.0)
    #>>
    x = Vector{Float64}(undef, T)
    cur = x0
    for t in 1:T
        cur = exp(μ + σ * randn(rng)) * cur + b
        x[t] = cur
    end
    return x
    #<<
end

"""
    topple!(z::Matrix{Int}) -> Int

Relax a Bak–Tang–Wiesenfeld sandpile with open boundaries: while any site holds 4 or more
grains it loses 4 and each of its (up to four) nearest neighbours gains 1; grains pushed off
the edge are lost. Return the avalanche size, i.e. the total number of topplings.
"""
function topple!(z::Matrix{Int})
    #>>
    n1, n2 = size(z)
    stack = findall(>=(4), z)
    size_ = 0
    while !isempty(stack)
        c = pop!(stack)
        z[c] < 4 && continue
        z[c] -= 4
        size_ += 1
        i, j = c[1], c[2]
        for (a, b) in ((i - 1, j), (i + 1, j), (i, j - 1), (i, j + 1))
            (1 <= a <= n1 && 1 <= b <= n2) || continue
            z[a, b] += 1
            z[a, b] >= 4 && push!(stack, CartesianIndex(a, b))
        end
        z[c] >= 4 && push!(stack, c)
    end
    return size_
    #<<
end

"""
    sandpile_avalanches(rng, L, n; warmup=n) -> Vector{Int}

Start from an empty `L × L` pile. Drop grains one at a time on uniformly random sites, calling
`topple!` after each. Discard the first `warmup` drops and return the avalanche sizes of the next `n`.
"""
function sandpile_avalanches(rng, L, n; warmup = n)
    #>>
    z = zeros(Int, L, L)
    out = Vector{Int}(undef, n)
    for t in 1:(warmup+n)
        z[rand(rng, 1:L), rand(rng, 1:L)] += 1
        s = topple!(z)
        t > warmup && (out[t-warmup] = s)
    end
    return out
    #<<
end
