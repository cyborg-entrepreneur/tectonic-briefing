# Module 15 · Uncertainty quantification for simulation models
# Lesson: lessons/15_uq_calibration.md      Check: check(15)
using Random, Statistics, LinearAlgebra

"""
    sobol_indices(rng, f, d, N) -> (first, total)

Variance-based global sensitivity analysis for `f(x::Vector)` with `d` independent inputs
uniform on [0, 1]. Draw two N × d sample matrices A and B. For each input i let ABᵢ be A with
column i taken from B. With V the variance of the outputs of A and B pooled:

    first[i] = mean( f(B) .* (f(ABᵢ) .- f(A)) ) / V          (Saltelli et al. 2010)
    total[i] = mean( (f(A) .- f(ABᵢ)).^2 ) / (2V)            (Jansen 1999)
"""
function sobol_indices(rng, f, d, N)
    #>>
    A = rand(rng, N, d)
    B = rand(rng, N, d)
    fA = [f(A[n, :]) for n in 1:N]
    fB = [f(B[n, :]) for n in 1:N]
    V = var(vcat(fA, fB))
    first = zeros(d)
    total = zeros(d)
    for i in 1:d
        AB = copy(A)
        AB[:, i] = B[:, i]
        fAB = [f(AB[n, :]) for n in 1:N]
        first[i] = mean(fB .* (fAB .- fA)) / V
        total[i] = mean((fA .- fAB) .^ 2) / (2V)
    end
    return (first = first, total = total)
    #<<
end

"""
    abc_rejection(rng, prior, simulate, observed; n=20_000, keep=0.01) -> Vector{Float64}

Approximate Bayesian computation by rejection. Draw `n` parameters with `prior(rng)`, simulate a
scalar summary statistic for each with `simulate(rng, θ)`, and return the parameters whose
summaries are among the fraction `keep` closest to `observed`.
"""
function abc_rejection(rng, prior, simulate, observed; n = 20_000, keep = 0.01)
    #>>
    θs = Vector{Float64}(undef, n)
    ds = Vector{Float64}(undef, n)
    for i in 1:n
        θs[i] = prior(rng)
        ds[i] = abs(simulate(rng, θs[i]) - observed)
    end
    m = ceil(Int, keep * n)
    return θs[partialsortperm(ds, 1:m)]
    #<<
end

"""
    conformal_radius(scores, α) -> Float64

Split conformal prediction. Given calibration scores (absolute residuals) from n held-out
points, return the ⌈(n + 1)(1 − α)⌉-th smallest, or `Inf` if that rank exceeds n. The interval
prediction ± radius then covers a new exchangeable point with probability at least 1 − α,
whatever the model and whatever the noise distribution.
"""
function conformal_radius(scores, α)
    #>>
    n = length(scores)
    k = ceil(Int, (n + 1) * (1 - α))
    k > n && return Inf
    return sort(scores)[k]
    #<<
end

"""
    coverage(pred, radius, y) -> Float64

Fraction of outcomes `y` falling within `radius` of the predictions.
"""
function coverage(pred, radius, y)
    #>>
    return mean(abs.(y .- pred) .<= radius)
    #<<
end

"""
    jacobian_fd(f, θ; h=1e-6) -> Matrix{Float64}

Central finite-difference Jacobian of a vector-valued `f` at `θ`: column j is
(f(θ + h·eⱼ) − f(θ − h·eⱼ)) / 2h.
"""
function jacobian_fd(f, θ; h = 1e-6)
    #>>
    y = f(θ)
    J = zeros(length(y), length(θ))
    for j in eachindex(θ)
        e = zeros(length(θ))
        e[j] = h
        J[:, j] = (f(θ .+ e) .- f(θ .- e)) ./ 2h
    end
    return J
    #<<
end

"""
    sloppiness(J) -> Float64

log10 of the ratio of the largest to the smallest eigenvalue of JᵀJ (the Fisher information for
unit Gaussian noise): the number of decades separating the best- and worst-constrained
parameter combinations.
"""
function sloppiness(J)
    #>>
    ev = eigvals(Symmetric(J' * J))
    return log10(maximum(ev) / minimum(ev))
    #<<
end
