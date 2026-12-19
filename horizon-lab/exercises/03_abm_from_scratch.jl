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
    TODO()
end

"""
    same_fraction(grid, i, j) -> Float64

Among the occupied cells in the Moore neighbourhood (8 neighbours, periodic) of the agent at
`(i, j)`, the fraction sharing its group. Defined as 1.0 when it has no occupied neighbours.
"""
function same_fraction(grid, i, j)
    TODO()
end

"""
    step!(grid, rng; tol) -> Int

One sweep. Visit every agent present at the start of the sweep in a uniformly random order.
An agent whose `same_fraction` is strictly below `tol` moves to a uniformly random empty cell.
Return the number of moves made.
"""
function step!(grid, rng; tol)
    TODO()
end

"""
    segregation(grid) -> Float64

Mean of `same_fraction` over all occupied cells.
"""
function segregation(grid)
    TODO()
end

"""
    run_schelling!(grid, rng; tol, maxsteps=200) -> Vector{Float64}

Call `step!` until a sweep makes no move or `maxsteps` sweeps have run. Return the segregation
index before the first sweep and after every sweep (so the vector has `sweeps + 1` entries).
"""
function run_schelling!(grid, rng; tol, maxsteps = 200)
    TODO()
end
