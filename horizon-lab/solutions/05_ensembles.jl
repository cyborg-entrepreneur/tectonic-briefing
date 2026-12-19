# Module 05 · Ensembles: replicates, common random numbers, and two kinds of variance
# Lesson: lessons/05_ensembles.md      Check: check(5)
using Random, Statistics

# Throughout, a "simulator" is a function `sim(θ, rng) -> Float64`.

"""
    mcse(x) -> Float64

Monte Carlo standard error of the mean of independent replicates: `std(x) / sqrt(n)`.
"""
function mcse(x)
    #>>
    return std(x) / sqrt(length(x))
    #<<
end

"""
    replicates_needed(sd, halfwidth; z=1.96) -> Int

Smallest number of independent replicates for which a normal-theory confidence interval for
the mean has half-width at most `halfwidth`, given replicate standard deviation `sd`.
"""
function replicates_needed(sd, halfwidth; z = 1.96)
    #>>
    return ceil(Int, (z * sd / halfwidth)^2)
    #<<
end

"""
    bootstrap_ci(rng, x; B=2000, level=0.95) -> (lo, hi)

Percentile bootstrap interval for the mean: resample `x` with replacement `B` times,
take the `(1-level)/2` and `(1+level)/2` quantiles of the resampled means.
"""
function bootstrap_ci(rng, x; B = 2000, level = 0.95)
    #>>
    n = length(x)
    means = [mean(x[rand(rng, 1:n)] for _ in 1:n) for _ in 1:B]
    α = (1 - level) / 2
    return (quantile(means, α), quantile(means, 1 - α))
    #<<
end

"""
    paired_differences(sim, θa, θb, seeds) -> Vector{Float64}

Common random numbers. For each seed run both parameter settings from the *same* RNG state
(`Xoshiro(seed)` constructed twice) and return `sim(θa, ·) - sim(θb, ·)`.
"""
function paired_differences(sim, θa, θb, seeds)
    #>>
    return [sim(θa, Xoshiro(s)) - sim(θb, Xoshiro(s)) for s in seeds]
    #<<
end

"""
    independent_differences(sim, θa, θb, seeds) -> Vector{Float64}

The naive design for comparison: setting `a` uses `Xoshiro(seed)`, setting `b` uses a different
stream, `Xoshiro(seed + 1_000_003)`.
"""
function independent_differences(sim, θa, θb, seeds)
    #>>
    return [sim(θa, Xoshiro(s)) - sim(θb, Xoshiro(s + 1_000_003)) for s in seeds]
    #<<
end

"""
    threaded_ensemble(sim, θ, seeds) -> Vector{Float64}

Run one replicate per seed with `Threads.@threads`, writing into a preallocated vector.
Each replicate owns its RNG, so the result is identical whatever the thread count.
"""
function threaded_ensemble(sim, θ, seeds)
    #>>
    out = Vector{Float64}(undef, length(seeds))
    Threads.@threads for k in eachindex(seeds)
        out[k] = sim(θ, Xoshiro(seeds[k]))
    end
    return out
    #<<
end

"""
    variance_decomposition(Y::AbstractMatrix) -> (between, within)

`Y[i, j]` is the output for parameter draw `i` and replicate seed `j`. By the law of total
variance, Var(Y) = Var(E[Y|θ]) + E[Var(Y|θ)]. Return the plug-in estimates:
`between` = variance (corrected) of the row means, `within` = mean of the row variances (corrected).
"""
function variance_decomposition(Y::AbstractMatrix)
    #>>
    rowmeans = vec(mean(Y; dims = 2))
    rowvars = vec(var(Y; dims = 2))
    return (between = var(rowmeans), within = mean(rowvars))
    #<<
end
