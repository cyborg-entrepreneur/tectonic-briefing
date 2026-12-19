using Random, Statistics

# a toy simulator: a noisy random walk whose drift is the parameter
walk(θ, rng) = sum(θ + randn(rng) for _ in 1:50) / 50

exercise("5.1", "Monte Carlo error and how many replicates you need";
    hint = "`std(x) / sqrt(length(x))`, and solve z·sd/√n ≤ h for n, rounding up with `ceil(Int, ...)`.") do
    @check S.mcse([1.0, 3.0]) ≈ 1.0
    @check S.replicates_needed(1.0, 0.1) == 385
    @check S.replicates_needed(2.0, 0.1) == 1537
    @check S.replicates_needed(1.0, 0.05; z = 1.0) == 400
end

exercise("5.2", "a percentile bootstrap interval";
    hint = "A resampled mean is `mean(x[rand(rng, 1:n)] for _ in 1:n)`. Collect B of them and call `quantile`.") do
    x = randn(Xoshiro(1), 400) .+ 3
    lo, hi = S.bootstrap_ci(Xoshiro(2), x)
    @check lo < mean(x) < hi
    @check 0.15 < hi - lo < 0.25                 # ≈ 2·1.96/√400
    lo2, hi2 = S.bootstrap_ci(Xoshiro(2), x; level = 0.5)
    @check hi2 - lo2 < hi - lo
    @check S.bootstrap_ci(Xoshiro(2), x) == (lo, hi)
end

exercise("5.3", "common random numbers shrink the noise of a comparison";
    hint = "Construct `Xoshiro(s)` separately for each of the two runs so both start from the same state.") do
    seeds = 1:400
    p = S.paired_differences(walk, 0.3, 0.2, seeds)
    q = S.independent_differences(walk, 0.3, 0.2, seeds)
    @check length(p) == 400
    @check isapprox(mean(p), 0.1; atol = 1e-8)   # here the noise cancels exactly
    @check isapprox(mean(q), 0.1; atol = 0.05)
    @check var(p) < 1e-10
    @check var(q) > 0.02
end

exercise("5.4", "a threaded ensemble that does not depend on the thread count";
    hint = "`out = Vector{Float64}(undef, length(seeds))`, then `Threads.@threads for k in eachindex(seeds)`; build `Xoshiro(seeds[k])` inside the loop.") do
    seeds = collect(1:64)
    serial = [walk(0.1, Xoshiro(s)) for s in seeds]
    @check S.threaded_ensemble(walk, 0.1, seeds) == serial
    @check S.threaded_ensemble(walk, 0.1, 10:12) == [walk(0.1, Xoshiro(s)) for s in 10:12]
end

exercise("5.5", "parameter uncertainty versus intrinsic stochasticity";
    hint = "`mean(Y; dims = 2)` and `var(Y; dims = 2)` work along rows; wrap them in `vec`. Return a NamedTuple `(between = ..., within = ...)`.") do
    Y = [1.0 3.0; 5.0 7.0]
    d = S.variance_decomposition(Y)
    @check d.between ≈ 8.0
    @check d.within ≈ 2.0
    rng = Xoshiro(3)
    θs = 2 .* randn(rng, 300)
    Z = [θ + 0.5 * randn(rng) for θ in θs, _ in 1:40]
    e = S.variance_decomposition(Z)
    @check isapprox(e.within, 0.25; atol = 0.03)
    @check isapprox(e.between, 4.0; atol = 0.8)
end
