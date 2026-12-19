# Module 03 · An ABM from scratch: Schelling on a torus, no framework
# Lesson: lessons/03_abm_from_scratch.md      Check: check(3)
using Random

# The world is a square `Matrix{Int}`: 0 is an empty cell, 1 and 2 are the two groups.
# Boundaries are periodic: `mod1(i + di, L)` wraps an index.

"""
    init_grid(rng, L, density) -> Matrix{Int}

An `L × L` grid. Each cell is occupied with probability `density`; an occupied cell is
group 1 or group 2 with equal probability.
"""
function init_grid(rng, L, density)
    #>>
    g = zeros(Int, L, L)
    for k in eachindex(g)
        if rand(rng) < density
            g[k] = rand(rng, 1:2)
        end
    end
    return g
    #<<
end

"""
    same_fraction(grid, i, j) -> Float64

Among the occupied cells in the Moore neighbourhood (8 neighbours, periodic) of the agent at
`(i, j)`, the fraction sharing its group. Defined as 1.0 when it has no occupied neighbours.
"""
function same_fraction(grid, i, j)
    #>>
    L1, L2 = size(grid)
    me = grid[i, j]
    same = occ = 0
    for dj in -1:1, di in -1:1
        (di == 0 && dj == 0) && continue
        v = grid[mod1(i + di, L1), mod1(j + dj, L2)]
        v == 0 && continue
        occ += 1
        same += (v == me)
    end
    return occ == 0 ? 1.0 : same / occ
    #<<
end

"""
    step!(grid, rng; tol) -> Int

One sweep. Visit every agent present at the start of the sweep in a uniformly random order.
An agent whose `same_fraction` is strictly below `tol` moves to a uniformly random empty cell.
Return the number of moves made.
"""
function step!(grid, rng; tol)
    #>>
    agents = shuffle!(rng, findall(!=(0), grid))
    empties = findall(==(0), grid)
    isempty(empties) && return 0
    moves = 0
    for pos in agents
        if same_fraction(grid, pos[1], pos[2]) < tol
            k = rand(rng, eachindex(empties))
            dest = empties[k]
            grid[dest] = grid[pos]
            grid[pos] = 0
            empties[k] = pos
            moves += 1
        end
    end
    return moves
    #<<
end

"""
    segregation(grid) -> Float64

Mean of `same_fraction` over all occupied cells.
"""
function segregation(grid)
    #>>
    tot = 0.0
    n = 0
    for pos in CartesianIndices(grid)
        grid[pos] == 0 && continue
        tot += same_fraction(grid, pos[1], pos[2])
        n += 1
    end
    return tot / n
    #<<
end

"""
    run_schelling!(grid, rng; tol, maxsteps=200) -> Vector{Float64}

Call `step!` until a sweep makes no move or `maxsteps` sweeps have run. Return the segregation
index before the first sweep and after every sweep (so the vector has `sweeps + 1` entries).
"""
function run_schelling!(grid, rng; tol, maxsteps = 200)
    #>>
    hist = [segregation(grid)]
    for _ in 1:maxsteps
        moves = step!(grid, rng; tol)
        push!(hist, segregation(grid))
        moves == 0 && break
    end
    return hist
    #<<
end
