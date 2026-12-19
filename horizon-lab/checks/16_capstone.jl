using Random, Statistics

exercise("16.1", "a Pitman–Yor choice driven by a supplied uniform";
    hint = "Same walk as 14.1 with `v = u * (θ + sum(sizes))` in place of an RNG draw. With no types yet, the answer is always 1.") do
    @check S.py_pick(0.7, Int[], 2.0, 0.5) == 1
    @check S.py_pick(0.1, [3, 1], 1.0, 0.0) == 3
    @check S.py_pick(0.5, [3, 1], 1.0, 0.0) == 1
    @check S.py_pick(0.9, [3, 1], 1.0, 0.0) == 2
    @check S.py_pick(0.3, [3, 1], 1.0, 0.5) == 3
    @check S.py_pick(0.5, [3, 1], 1.0, 0.5) == 1
    @check S.py_pick(0.95, [3, 1], 1.0, 0.5) == 2
    @check S.py_pick(0.999999, [3, 1], 1.0, 0.5) == 2
end

exercise("16.2", "the market model";
    hint = "Follow the six numbered steps literally. Keep four parallel vectors (sizes, est, quality, here) and `push!` to all of them when a type is born; zero `here` at the start of each period. Running mean: est[c] += (r − est[c]) / sizes[c] after incrementing sizes[c].") do
    r = S.simulate_market(Xoshiro(1))
    @check size(r.logw) == (201, 100)
    @check size(r.choices) == (200, 100)
    @check length(r.ntypes) == 201
    @check all(==(0.0), r.logw[1, :])
    @check r.ntypes[1] == 0
    @check issorted(r.ntypes)
    @check extrema(r.choices) == (1, r.ntypes[end])
    @check r.choices[1, 1] == 1
    @check all(isfinite, r.logw)
    @check S.simulate_market(Xoshiro(1)).logw == r.logw
    # the random stream: one agent, one period, no noise — its return is the quality it created
    rng = Xoshiro(9); rand(rng); rand(rng); z1 = randn(rng)
    one = S.simulate_market(Xoshiro(9); n = 1, T = 1, noise = 0.0, caution = [0.0])
    @check one.logw[2, 1] ≈ 0.15 * z1
    # crowding: the second agent into the same type in the same period earns crowd/n less
    two = S.simulate_market(Xoshiro(9); n = 2, T = 1, noise = 0.0, qsd = 0.0, θ = 1e-12, crowd = 0.3, caution = zeros(2))
    @check two.logw[2, :] ≈ [0.0, -0.15]
    # a market of the cautious adopts fewer novel types than a market of the bold
    bold = sum(S.simulate_market(Xoshiro(s)).ntypes[end] for s in 1:6)
    wary = sum(S.simulate_market(Xoshiro(s); caution = fill(1.0, 100)).ntypes[end] for s in 1:6)
    @check wary < bold
end

exercise("16.3", "survival with absorbing ruin";
    hint = "Carry a BitVector `alive`; once an agent's log-wealth dips below the floor it stays dead.") do
    lw = [0.0 0.0 0.0
          -2.0 0.1 0.0
          0.5 0.2 -3.0
          0.5 0.2 1.0]
    @check S.survival_curve(lw; floor = -1.0) ≈ [1.0, 2 / 3, 1 / 3, 1 / 3]
    @check S.survival_curve(lw; floor = -10.0) == ones(4)
    r = S.simulate_market(Xoshiro(2); caution = fill(1.0, 100))
    sc = S.survival_curve(r.logw)
    @check sc[1] == 1.0
    @check issorted(sc; rev = true)
end

exercise("16.4", "how long does a ranking last?";
    hint = "Ranks are `invperm(sortperm(v))`; Spearman is `cor` of the two rank vectors.") do
    @check S.spearman([1.0, 2.0, 3.0], [10.0, 20.0, 35.0]) ≈ 1.0
    @check S.spearman([1.0, 2.0, 3.0], [3.0, 2.0, 1.0]) ≈ -1.0
    @check S.spearman([1.0, 2.0, 3.0, 4.0], [1.0, 3.0, 2.0, 4.0]) ≈ 0.8
    r = S.simulate_market(Xoshiro(2))
    @check S.rank_persistence(r.logw, 20, 0) ≈ 1.0
    @check S.rank_persistence(r.logw, 20, 5) > S.rank_persistence(r.logw, 20, 150)
end

exercise("16.5", "a twin experiment";
    hint = "`vec(mean(a .!= b; dims = 2))`.") do
    @check S.choice_divergence([1 2; 3 4], [1 2; 3 5]) == [0.0, 0.5]
    base = S.simulate_market(Xoshiro(1))
    @check all(==(0.0), S.choice_divergence(base.choices, S.simulate_market(Xoshiro(1)).choices))
    # same random numbers, one agent out of a hundred made cautious
    c = zeros(100); c[1] = 1.0
    twin = S.simulate_market(Xoshiro(1); caution = c)
    d = S.choice_divergence(base.choices, twin.choices)
    @check length(d) == 200
    @check maximum(d) > 0.2                        # one changed disposition, a different market
end
