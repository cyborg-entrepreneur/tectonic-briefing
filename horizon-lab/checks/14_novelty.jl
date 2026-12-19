using Random, Statistics

exercise("14.1", "the Pitman–Yor process";
    hint = "Draw u uniform on [0, θ + i − 1). If u < θ + σK open a new type; otherwise subtract that and walk through the types, each of weight n_k − σ.") do
    a = S.pitman_yor(Xoshiro(1), 10_000, 5.0)
    @check length(a) == 10_000
    @check a[1] == 1
    @check sort(unique(a)) == collect(1:maximum(a))
    @check 22 < maximum(a) < 58                   # E[K] ≈ θ·log(1 + n/θ) ≈ 38
    b = S.pitman_yor(Xoshiro(2), 10_000, 5.0; σ = 0.5)
    @check 300 < maximum(b) < 650                 # power-law growth: E[K] ≈ 4.6·n^0.5
    @check S.pitman_yor(Xoshiro(1), 10_000, 5.0) == a
    @check maximum(S.pitman_yor(Xoshiro(3), 2000, 1e-9)) == 1    # θ → 0: nothing new, ever
end

exercise("14.2", "counting discoveries";
    hint = "Push each value into a `Set` and record its length.") do
    @check S.distinct_curve([3, 3, 7, 3, 9, 7]) == [1, 1, 2, 2, 3, 3]
    @check S.distinct_curve(collect("abca")) == [1, 2, 3, 3]
end

exercise("14.3", "Good–Turing: estimating the mass of what you have not seen";
    hint = "Count occurrences in a Dict; the estimate is (number of types with count 1) / (sample size).") do
    @check S.good_turing([1, 1, 2, 3, 3, 3, 4]) ≈ 2 / 7
    @check S.good_turing([5, 5, 5]) == 0.0
    n, θ, σ = 20_000, 5.0, 0.5
    seq = S.pitman_yor(Xoshiro(4), n, θ; σ)
    truth = (θ + σ * maximum(seq)) / (θ + n)      # the process's actual probability of a new type next
    @check isapprox(S.good_turing(seq), truth; atol = 0.004)
end

exercise("14.4", "Heaps' law";
    hint = "Regress log D(t) on log t: slope = cov(x, y)/var(x).") do
    @check isapprox(S.heaps_exponent(collect(1:5000)), 1.0; atol = 1e-8)
    seq = S.pitman_yor(Xoshiro(5), 100_000, 5.0; σ = 0.5)
    @check isapprox(S.heaps_exponent(seq; tmin = 1000), 0.5; atol = 0.08)
    crp = S.pitman_yor(Xoshiro(5), 100_000, 5.0)
    @check S.heaps_exponent(crp; tmin = 1000) < 0.25          # logarithmic growth, no power law
end

exercise("14.5", "an urn whose space of possibilities grows when explored";
    hint = "Keep the urn as a `Vector{Int}` of balls and a `drawn` flag per colour. On a first draw of a colour, push ν+1 new colour ids (and extend `drawn`).") do
    s = S.triggering_urn(Xoshiro(6), 200_000; ρ = 4, ν = 2)
    @check length(s) == 200_000
    @check s[1] in 1:3
    @check isapprox(S.heaps_exponent(s; tmin = 2000), 0.5; atol = 0.08)     # β = ν/ρ
    s2 = S.triggering_urn(Xoshiro(6), 200_000; ρ = 4, ν = 1)
    @check isapprox(S.heaps_exponent(s2; tmin = 2000), 0.25; atol = 0.08)
    fast = S.triggering_urn(Xoshiro(7), 50_000; ρ = 2, ν = 4)
    @check S.heaps_exponent(fast; tmin = 2000) > 0.9           # ν > ρ: novelty at a constant rate
    @check S.triggering_urn(Xoshiro(6), 500) == S.triggering_urn(Xoshiro(6), 500)
end

exercise("14.6", "reverse Bayesianism: growing the state space coherently";
    hint = "Scale the old probabilities by (1 − q_new) and append q_new.") do
    p = [0.5, 0.3, 0.2]
    q = S.extend_awareness(p, 0.1)
    @check length(q) == 4
    @check sum(q) ≈ 1.0
    @check q[4] ≈ 0.1
    @check q[1] / q[2] ≈ p[1] / p[2]
    @check q[2] / q[3] ≈ p[2] / p[3]
    @check S.extend_awareness(p, 0.0)[1:3] ≈ p
end
