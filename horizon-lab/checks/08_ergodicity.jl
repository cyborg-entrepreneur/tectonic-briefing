using Random, Statistics

exercise("8.1", "two growth rates for one gamble";
    hint = "Ensemble: log of the expected multiplier. Time: expected log of the multiplier. Jensen's inequality orders them.") do
    @check S.ensemble_growth(1.5, 0.6, 0.5) ≈ log(1.05)
    @check S.time_growth(1.5, 0.6, 0.5) ≈ 0.5 * log(0.9)
    @check S.ensemble_growth(1.5, 0.6, 0.5) > 0 > S.time_growth(1.5, 0.6, 0.5)
    @check S.time_growth(2.0, 0.5, 0.5) ≈ 0.0
end

exercise("8.2", "a single trajectory, in logs";
    hint = "`lw[t+1] = lw[t] + (rand(rng) < p ? log(up) : log(down))`.") do
    lw = S.log_wealth_path(Xoshiro(1), 100_000)
    @check length(lw) == 100_001
    @check lw[1] == 0.0
    @check all(isfinite, lw)
    @check isapprox(lw[end] / 100_000, 0.5 * log(0.9); atol = 0.01)
    @check S.log_wealth_path(Xoshiro(1), 10; p = 1.0)[end] ≈ 10 * log(1.5)
end

exercise("8.3", "the finite ensemble interpolates between the two";
    hint = "`logmeanexp`: m = maximum(x); m + log(mean(exp.(x .- m))). Then divide the log of the average final wealth by T.") do
    @check S.logmeanexp([0.0, 0.0]) ≈ 0.0
    @check S.logmeanexp([1000.0, 1000.0]) ≈ 1000.0
    @check S.logmeanexp([log(1.0), log(3.0)]) ≈ log(2.0)
    wide = S.finite_ensemble_growth(Xoshiro(2), 200_000, 5)        # many players, short horizon
    @check isapprox(wide, log(1.05); atol = 0.01)
    long = S.finite_ensemble_growth(Xoshiro(3), 10, 20_000)        # few players, long horizon
    @check isapprox(long, 0.5 * log(0.9); atol = 0.02)
end

exercise("8.4", "the Kelly criterion maximises the time average";
    hint = "Differentiate p·log(1 + f·b) + (1 − p)·log(1 − f) in f and set to zero.") do
    @check S.kelly_fraction(0.6, 1.0) ≈ 0.2
    @check S.kelly_fraction(0.5, 2.0) ≈ 0.25
    fs = 0.0:0.001:0.99
    best = fs[argmax([S.kelly_growth(f, 0.6, 1.0) for f in fs])]
    @check isapprox(best, S.kelly_fraction(0.6, 1.0); atol = 0.002)
    @check S.kelly_growth(0.0, 0.6, 1.0) == 0.0
    @check S.kelly_growth(0.5, 0.6, 1.0) < 0        # betting too much of a favourable bet loses
end

exercise("8.5", "pooling raises the time-average growth rate";
    hint = "Each round: draw N multipliers, average them, add the log of the average to a running sum.") do
    g1 = S.pooled_growth(Xoshiro(4), 1, 40_000)
    g4 = S.pooled_growth(Xoshiro(4), 4, 40_000)
    g50 = S.pooled_growth(Xoshiro(4), 50, 40_000)
    @check isapprox(g1, 0.5 * log(0.9); atol = 0.01)
    @check g1 < g4 < g50 < log(1.05)
    @check g4 > 0                                   # four cooperators turn a losing game into a winning one
    @check isapprox(g50, log(1.05); atol = 0.01)
end
