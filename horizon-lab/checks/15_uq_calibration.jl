using Random, Statistics, LinearAlgebra

exercise("15.1", "Sobol indices by the Saltelli design";
    hint = "Evaluate f on the rows of A and B once. For each i, copy A, overwrite column i with B's, evaluate again, and apply the two estimator formulas from the docstring.") do
    ishigami(x) = (z = 2π .* x .- π; sin(z[1]) + 7 * sin(z[2])^2 + 0.1 * z[3]^4 * sin(z[1]))
    s = S.sobol_indices(Xoshiro(1), ishigami, 3, 2^15)
    @check isapprox(s.first[1], 0.314; atol = 0.04)
    @check isapprox(s.first[2], 0.442; atol = 0.04)
    @check isapprox(s.first[3], 0.0; atol = 0.04)
    @check isapprox(s.total[1], 0.558; atol = 0.04)
    @check isapprox(s.total[3], 0.244; atol = 0.04)   # input 3 matters only through interaction
    add = S.sobol_indices(Xoshiro(2), x -> x[1] + 2x[2], 2, 2^14)
    @check isapprox(add.first[1], 0.2; atol = 0.03)
    @check isapprox(sum(add.first), 1.0; atol = 0.05)       # additive model: no interactions
end

exercise("15.2", "calibration without a likelihood: ABC";
    hint = "Store θᵢ and the distance |simulate(rng, θᵢ) − observed|. Return θ at the `ceil(Int, keep·n)` smallest distances (`partialsortperm(ds, 1:m)`).") do
    prior(rng) = 10 * rand(rng) - 5
    sim(rng, θ) = θ + randn(rng) / sqrt(50)          # the mean of 50 unit-variance observations
    post = S.abc_rejection(Xoshiro(3), prior, sim, 2.0)
    @check length(post) == 200
    @check isapprox(mean(post), 2.0; atol = 0.05)
    @check 0.1 < std(post) < 0.2                      # exact posterior sd is 1/√50 ≈ 0.141
    loose = S.abc_rejection(Xoshiro(3), prior, sim, 2.0; keep = 0.5)
    @check std(loose) > 5 * std(post)                 # a loose tolerance returns the prior
end

exercise("15.3", "distribution-free prediction intervals";
    hint = "Rank k = ceil(Int, (n + 1)(1 − α)); return `sort(scores)[k]`, or Inf when k > n.") do
    @check S.conformal_radius(collect(1.0:9.0), 0.2) == 8.0
    @check S.conformal_radius([1.0, 2.0], 0.1) == Inf
    @check S.coverage([0.0, 0.0, 0.0, 0.0], 1.0, [0.5, -0.5, 2.0, 1.0]) == 0.75
    rng = Xoshiro(4)
    heavy(n) = [(rand(rng) < 0.5 ? -1 : 1) * (rand(rng)^(-1 / 1.5) - 1) for _ in 1:n]   # infinite variance
    model(x) = 1.5 .* x                                # deliberately wrong: the truth has slope 2
    xc = randn(rng, 1000); yc = 2 .* xc .+ heavy(1000)
    xt = randn(rng, 50_000); yt = 2 .* xt .+ heavy(50_000)
    r = S.conformal_radius(abs.(yc .- model(xc)), 0.1)
    @check 0.88 < S.coverage(model(xt), r, yt) < 0.925
    r2 = S.conformal_radius(abs.(yc .- model(xc)), 0.5)
    @check r2 < r
end

exercise("15.4", "sloppy models";
    hint = "Perturb one coordinate at a time by ±h. For sloppiness: `eigvals(Symmetric(J' * J))`.") do
    lin(θ) = [θ[1] + 2θ[2], 3θ[1], -θ[2]]
    @check isapprox(S.jacobian_fd(lin, [0.3, 0.7]), [1.0 2.0; 3.0 0.0; 0.0 -1.0]; atol = 1e-8)
    @check S.sloppiness([1.0 0.0; 0.0 1.0]) ≈ 0.0
    @check S.sloppiness([10.0 0.0; 0.0 1.0]) ≈ 2.0
    ts = 0.5:0.5:5
    decay(θ) = [sum(exp(-k * t) for k in θ) for t in ts]
    two = S.sloppiness(S.jacobian_fd(decay, [1.0, 1.2]))
    three = S.sloppiness(S.jacobian_fd(decay, [1.0, 1.2, 1.4]))
    @check two > 2
    @check three > two + 1.5                             # every added rate costs decades of identifiability
end
