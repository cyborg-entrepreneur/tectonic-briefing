using Random, Statistics

exercise("10.1", "Shannon entropy and empirical frequencies";
    hint = "`-sum(q > 0 ? q * log2(q) : 0.0 for q in p)`. For frequencies, count into a Dict and divide by the total.") do
    @check S.shannon([0.5, 0.5]) ≈ 1.0
    @check S.shannon([1.0, 0.0]) == 0.0
    @check S.shannon(fill(1 / 8, 8)) ≈ 3.0
    @check sort(S.frequencies([:a, :b, :a, :a])) ≈ [0.25, 0.75]
    @check sum(S.frequencies("mississippi")) ≈ 1.0
end

exercise("10.2", "block entropy and the entropy rate";
    hint = "Words are `Tuple(@view s[i:i+L-1])` for i in 1:length(s)-L+1. The rate is the increment H(L) − H(L−1).") do
    coin = rand(Xoshiro(1), 0:1, 200_000)
    @check S.block_entropy(coin, 0) == 0.0
    @check isapprox(S.block_entropy(coin, 3), 3.0; atol = 0.01)
    @check isapprox(S.entropy_rate(coin, 6), 1.0; atol = 0.01)
    per = repeat([0, 1], 5000)
    @check isapprox(S.block_entropy(per, 4), 1.0; atol = 1e-3)
    @check isapprox(S.entropy_rate(per, 4), 0.0; atol = 1e-3)
end

exercise("10.3", "structure hidden inside randomness: the golden-mean process";
    hint = "The process is a two-state Markov chain. Excess entropy: H(L) − L·(H(L) − H(L−1)).") do
    g = S.golden_mean(Xoshiro(2), 300_000)
    @check !any(g[i] == 1 && g[i+1] == 1 for i in 1:length(g)-1)
    @check isapprox(mean(g), 1 / 3; atol = 0.01)
    @check isapprox(S.entropy_rate(g, 6), 2 / 3; atol = 0.01)
    @check isapprox(S.excess_entropy(g, 6), S.shannon([1 / 3, 2 / 3]) - 2 / 3; atol = 0.02)
    coin = rand(Xoshiro(1), 0:1, 200_000)
    @check abs(S.excess_entropy(coin, 6)) < 0.02
    per = repeat([0, 1], 5000)
    @check isapprox(S.excess_entropy(per, 4), 1.0; atol = 1e-2)   # zero rate, one bit of memory (the phase)
end

exercise("10.4", "permutation entropy tells chaos from noise";
    hint = "The ordinal pattern of a window is `Tuple(sortperm(window))`. Normalise by `log2(factorial(m))`.") do
    @check S.permutation_entropy(collect(1.0:100.0), 3) == 0.0
    noise = rand(Xoshiro(3), 100_000)
    @check S.permutation_entropy(noise, 4) > 0.995
    x = Vector{Float64}(undef, 100_000); x[1] = 0.3
    for t in 2:length(x)
        x[t] = 4 * x[t-1] * (1 - x[t-1])
    end
    pe = S.permutation_entropy(x, 4)
    @check 0.5 < pe < 0.9                         # deterministic: some orderings never occur
    @check isapprox(S.permutation_entropy([1.0, 2.0, 1.0, 2.0, 1.0], 2), 1.0; atol = 0.05)
end

exercise("10.5", "transfer entropy has a direction";
    hint = "Four plug-in entropies over t = 1…n−1: H(y′,y) − H(y) − H(y′,y,x) + H(y,x). Reuse `shannon(frequencies(...))` with tuple generators.") do
    rng = Xoshiro(4)
    x = rand(rng, 0:1, 100_000)
    y = vcat(0, x[1:end-1])                       # y copies x with a one-step delay
    @check isapprox(S.transfer_entropy(x, y), 1.0; atol = 0.01)
    @check S.transfer_entropy(y, x) < 0.01
    z = rand(rng, 0:1, 100_000)
    @check S.transfer_entropy(x, z) < 0.01
    noisy = [rand(rng) < 0.9 ? x[t-1] : 1 - x[t-1] for t in 2:length(x)]; pushfirst!(noisy, 0)
    @check isapprox(S.transfer_entropy(x, noisy), 1 - S.shannon([0.9, 0.1]); atol = 0.01)
end
