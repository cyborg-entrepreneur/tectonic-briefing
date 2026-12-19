using Random, Statistics

exercise("11.1", "a cascade that hinges on one person";
    hint = "Loop: r2 = count(<=(r), thresholds); stop when r2 == r.") do
    @check S.granovetter(0:99) == 100
    broken = collect(0:99); broken[2] = 2          # the person with threshold 1 now needs 2
    @check S.granovetter(broken) == 1
    @check S.granovetter(fill(1, 50)) == 0
    @check S.granovetter([0, 0, 3, 3, 3, 9]) == 2
    @check S.granovetter([0, 0, 2, 3, 3, 9]) == 5
end

exercise("11.2", "the fold bifurcation";
    hint = "Equilibria solve x³ − x = h. The cubic x³ − x has its local extrema at x = ±1/√3. For the count, compare the sign of the drift at successive grid points.") do
    @check S.critical_h() ≈ 2 / (3 * sqrt(3))
    @check S.n_equilibria(0.0) == 3
    @check S.n_equilibria(0.3) == 3
    @check S.n_equilibria(0.5) == 1
    @check S.n_equilibria(S.critical_h() - 1e-3) == 3
    @check S.n_equilibria(S.critical_h() + 1e-3) == 1
end

exercise("11.3", "noise plus slow forcing tips the system";
    hint = "x += drift(x, h)·dt + σ·√dt·randn(rng), once per element of `hs`.") do
    stay = S.euler_maruyama(Xoshiro(1), fill(0.0, 20_000))
    @check length(stay) == 20_000
    @check maximum(stay) < 0                       # small noise does not cross the barrier
    @check isapprox(mean(stay), -1.0; atol = 0.05)
    ramp = range(0.0, 0.6; length = 60_000)
    tip = S.euler_maruyama(Xoshiro(2), ramp)
    @check tip[1] < -0.9
    @check tip[end] > 1.0
    @check S.euler_maruyama(Xoshiro(2), ramp) == tip
    quiet = S.euler_maruyama(Xoshiro(3), fill(0.0, 1000); σ = 0.0, x0 = 0.5)
    @check isapprox(quiet[end], 1.0; atol = 1e-3)
end

exercise("11.4", "critical slowing down as an early warning";
    hint = "`ar1` is `cor` between the series and itself shifted by one. `rolling` is a comprehension over window starts 1:step:length(x)-w+1. Kendall τ: sum of sign(y[j] − y[i]) over pairs i<j, divided by the number of pairs.") do
    @check S.kendall_tau([1, 2, 3, 4]) == 1.0
    @check S.kendall_tau([4, 3, 2, 1]) == -1.0
    @check S.kendall_tau([1, 3, 2, 4]) ≈ 4 / 6
    @check S.rolling(sum, 1:10, 5) == [15, 40]
    @check S.rolling(sum, 1:6, 3; step = 1) == [6, 9, 12, 15]
    white = randn(Xoshiro(4), 50_000)
    @check abs(S.ar1(white)) < 0.02
    # approach the fold slowly but stop short of it, sampling every 10th step
    ramp = range(0.0, 0.36; length = 400_000)
    x = S.euler_maruyama(Xoshiro(5), ramp; σ = 0.01)[1:10:end]
    @check maximum(x) < 0                          # it has not tipped
    ac = S.rolling(S.ar1, x, 4000)
    sd = S.rolling(std, x, 4000)
    @check ac[end] > ac[1] + 0.05                  # memory lengthens
    @check sd[end] > 1.3 * sd[1]                   # fluctuations grow
    @check S.kendall_tau(ac) > 0.6
end

exercise("11.5", "hysteresis: the way back is not the way there";
    hint = "Write an inner `settle(x, h)` that takes `relax` Euler steps. Sweep forward recording, then sweep the indices in reverse *continuing from the final state*.") do
    hs = -0.6:0.05:0.6
    b = S.hysteresis(hs)
    @check length(b.up) == length(hs)
    mid = findfirst(==(0.0), hs)
    @check isapprox(b.up[mid], -1.0; atol = 1e-3)
    @check isapprox(b.down[mid], 1.0; atol = 1e-3)
    @check isapprox(b.up[end], b.down[end]; atol = 1e-6)
    @check isapprox(b.up[1], b.down[1]; atol = 1e-3)
    jump_up = hs[findfirst(>(0), b.up)]
    jump_down = hs[findlast(<(0), b.down)]
    @check isapprox(jump_up, 0.4; atol = 0.051)    # just past +h_c ≈ 0.385
    @check isapprox(jump_down, -0.4; atol = 0.051)
end
