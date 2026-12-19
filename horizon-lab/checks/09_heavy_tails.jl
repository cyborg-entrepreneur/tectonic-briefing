using Random, Statistics

exercise("9.1", "sample a Pareto law by inversion";
    hint = "If U is uniform on (0, 1], then xmin·U^(−1/α) has survival function (xmin/x)^α. Use `1 - rand(rng)` to avoid U = 0.") do
    x = S.rand_pareto(Xoshiro(1), 2.5, 200_000)
    @check length(x) == 200_000
    @check minimum(x) >= 1.0
    @check isapprox(mean(x .> 2), 2.0^-2.5; atol = 0.005)
    @check isapprox(mean(x), 2.5 / 1.5; atol = 0.02)
    @check minimum(S.rand_pareto(Xoshiro(1), 2.5, 100; xmin = 10.0)) >= 10.0
end

exercise("9.2", "the Hill estimator";
    hint = "`s = sort(x; rev = true)`; α̂ = k / Σ_{i≤k} log(s[i]/s[k+1]).") do
    x = S.rand_pareto(Xoshiro(2), 1.5, 100_000)
    @check isapprox(S.hill(x, 2000), 1.5; atol = 0.1)
    y = S.rand_pareto(Xoshiro(3), 3.0, 100_000)
    @check isapprox(S.hill(y, 2000), 3.0; atol = 0.2)
    @check S.hill([8.0, 4.0, 2.0, 1.0], 2) ≈ 2 / (log(4) + log(2))
end

exercise("9.3", "the max-to-sum diagnostic";
    hint = "Carry a running maximum and a running sum of |x|^p; store their ratio at every n.") do
    @check S.max_to_sum([1.0, 1.0, 2.0], 1) ≈ [1.0, 0.5, 0.5]
    @check S.max_to_sum([1.0, -3.0], 2) ≈ [1.0, 0.9]
    g = S.max_to_sum(randn(Xoshiro(4), 100_000), 4)
    @check g[end] < 0.01                          # the fourth moment of a Gaussian exists
    h = S.max_to_sum(S.rand_pareto(Xoshiro(5), 1.5, 100_000), 2)
    @check h[end] > 0.05                          # the variance of Pareto(1.5) does not
end

exercise("9.4", "multiplicative noise manufactures a power law";
    hint = "E[a^κ] = exp(κμ + κ²σ²/2) for lognormal a. Set it to 1. In the simulation, a = exp(μ + σ·randn(rng)).") do
    @check S.kesten_exponent(-0.1, sqrt(0.2)) ≈ 1.0
    @check S.kesten_exponent(-0.2, sqrt(0.2)) ≈ 2.0
    x = S.kesten(Xoshiro(6), 1_000_000)
    @check length(x) == 1_000_000
    @check minimum(x) > 1.0
    @check isapprox(S.hill(x, 3000), 1.0; atol = 0.2)
    x2 = S.kesten(Xoshiro(7), 1_000_000; μ = -0.2)
    @check isapprox(S.hill(x2, 3000), 2.0; atol = 0.45)
end

exercise("9.5", "a sandpile and its avalanches";
    hint = "Keep a stack of unstable sites. Pop one; if it still holds ≥ 4, subtract 4, count one toppling, add 1 to each in-bounds neighbour, and push any site that is now ≥ 4 (including the same site again).") do
    a = fill(4, 1, 1)
    @check S.topple!(a) == 1
    @check a == fill(0, 1, 1)
    b = [4 3]
    @check S.topple!(b) == 2
    @check b == [1 0]
    c = [8 0]
    @check S.topple!(c) == 2
    @check c == [0 2]
    d = fill(3, 5, 5)
    @check S.topple!(d) == 0
    av = S.sandpile_avalanches(Xoshiro(8), 30, 20_000)
    @check length(av) == 20_000
    @check median(av) <= 2
    @check maximum(av) > 500                       # no characteristic scale
    @check 0.3 < mean(av .== 0) < 0.8
end
