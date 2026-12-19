using Random

exercise("3.1", "initialise the grid";
    hint = "Loop over `eachindex(g)`; `rand(rng) < density` decides occupancy, `rand(rng, 1:2)` the group.") do
    g = S.init_grid(Xoshiro(1), 60, 0.8)
    @check size(g) == (60, 60)
    @check g isa Matrix{Int}
    @check issubset(unique(g), [0, 1, 2])
    @check 0.76 < count(!=(0), g) / 3600 < 0.84
    @check 0.45 < count(==(1), g) / count(!=(0), g) < 0.55
    @check S.init_grid(Xoshiro(1), 60, 0.8) == g
    @check all(==(0), S.init_grid(Xoshiro(1), 5, 0.0))
end

exercise("3.2", "the local same-group fraction";
    hint = "Double loop over di, dj in -1:1, skip (0,0), wrap with `mod1`. Count occupied and same-group neighbours separately.") do
    g = [1 2 0
         1 1 2
         0 2 2]
    # on a 3×3 torus every other cell is a neighbour of every cell
    @check S.same_fraction(g, 2, 2) ≈ 2 / 6
    @check S.same_fraction(g, 1, 2) ≈ 3 / 6
    lone = zeros(Int, 5, 5); lone[3, 3] = 1
    @check S.same_fraction(lone, 3, 3) == 1.0
    edge = zeros(Int, 6, 6); edge[1, 1] = 1; edge[6, 6] = 2; edge[1, 6] = 1
    @check S.same_fraction(edge, 1, 1) ≈ 0.5      # wraps around both edges
end

exercise("3.3", "one sweep of moves";
    hint = "`findall(!=(0), grid)` gives agent positions, `shuffle!(rng, ...)` the order. Keep a vector of empty cells and, after a move, overwrite the used slot with the vacated position.") do
    g = S.init_grid(Xoshiro(2), 30, 0.85)
    n1, n2 = count(==(1), g), count(==(2), g)
    m = S.step!(g, Xoshiro(3); tol = 0.5)
    @check m > 0
    @check (count(==(1), g), count(==(2), g)) == (n1, n2)
    h = copy(g)
    @check S.step!(h, Xoshiro(3); tol = 0.0) == 0
    @check h == g
    mono = ones(Int, 8, 8); mono[1, 1] = 0
    @check S.step!(mono, Xoshiro(3); tol = 0.9) == 0
    full = fill(1, 4, 4); full[2, 2] = 2
    @check S.step!(full, Xoshiro(3); tol = 0.5) == 0       # nowhere to go
end

exercise("3.4", "segregation emerges from mild preferences";
    hint = "`segregation` averages `same_fraction` over occupied cells. `run_schelling!` records it once before the loop and once after each sweep, and stops when `step!` returns 0.") do
    g = S.init_grid(Xoshiro(4), 40, 0.9)
    s0 = S.segregation(g)
    @check 0.45 < s0 < 0.55
    hist = S.run_schelling!(g, Xoshiro(5); tol = 0.375)
    @check hist[1] ≈ s0
    @check hist[end] ≈ S.segregation(g)
    @check hist[end] > 0.7                       # agents content with 3/8 end up with far more
    @check length(hist) < 201                    # it froze before the cap
    @check length(S.run_schelling!(S.init_grid(Xoshiro(4), 20, 0.9), Xoshiro(5); tol = 0.375, maxsteps = 2)) == 3
end
