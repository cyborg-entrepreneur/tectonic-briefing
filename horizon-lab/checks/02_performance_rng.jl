using Random, Statistics

exercise("2.1", "a type-stable accumulator";
    hint = "`acc = zero(T)` where `T` comes from the signature `xs::AbstractVector{T}`. Divide by `T(length(xs))`, or the Float32 case is promoted to Float64 on some paths.") do
    x = rand(Xoshiro(1), 100)
    @check S.stable_mean(x) ≈ sum(x) / 100
    @check S.stable_mean(Float32[1, 2, 4]) isa Float32
    @check Base.return_types(S.stable_mean, (Vector{Float64},)) == [Float64]
    @check Base.return_types(S.stable_mean, (Vector{Float32},)) == [Float32]
end

exercise("2.2", "an exchange kernel with zero allocations";
    hint = "Draw indices with `rand(rng, 1:n)`. Nothing here needs a temporary array; if you wrote `rand(rng, 1:n, 2)` that is the allocation.") do
    w = ones(Int, 100)
    rng = Xoshiro(7)
    @check S.exchange!(w, rng, 10) === w
    S.exchange!(w, rng, 10_000)
    @check sum(w) == 100
    @check minimum(w) >= 0
    @check maximum(w) > 1
    bytes = @allocated S.exchange!(w, rng, 10_000)
    @check bytes == 0
    z = zeros(Int, 5)
    S.exchange!(z, rng, 100)
    @check z == zeros(Int, 5)
end

exercise("2.3", "the Gini coefficient";
    hint = "Sort first. With x sorted ascending, G = 2·Σ(i·x[i]) / (n·Σx) − (n+1)/n.") do
    @check S.gini([1, 1, 1, 1]) ≈ 0.0
    @check S.gini([0, 0, 0, 1]) ≈ 0.75
    @check S.gini([3.0, 1.0]) ≈ 0.25
    @check S.gini([0, 0]) == 0.0
    v = [5, 1, 3]
    S.gini(v)
    @check v == [5, 1, 3]            # the caller's vector is not reordered
end

exercise("2.4", "seeded, global-free simulation";
    hint = "`rng = Xoshiro(seed)` and pass it down. Never call `rand()` with no rng. For `replicate_seeds`, `rand(Xoshiro(master), UInt64, k)`.") do
    a = S.simulate(11)
    Random.seed!(999); b = S.simulate(11)
    Random.seed!(123); c = S.simulate(11)
    @check a == b
    @check b == c
    @check S.simulate(12) != a
    @check sum(a) == 200
    @check length(S.simulate(3; n = 50, sweeps = 2)) == 50
    # with indivisible units and mean wealth 1 the stationary law is geometric: Gini = 2/3, not 1/2
    @check 0.62 < S.gini(S.simulate(5; n = 2000, sweeps = 200)) < 0.71
    s = S.replicate_seeds(42, 8)
    @check s == S.replicate_seeds(42, 8)
    @check length(unique(s)) == 8
    @check s != S.replicate_seeds(43, 8)
    @check eltype(s) == UInt64
end
