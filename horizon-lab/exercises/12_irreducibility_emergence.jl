# Module 12 · Irreducibility and emergence: automata, compressibility, causal scale
# Lesson: lessons/12_irreducibility_emergence.md      Check: check(12)

"""
    eca_step(cells::BitVector, rule::Integer) -> BitVector

One step of an elementary cellular automaton with periodic boundaries. The new value of a cell
is bit number 4·left + 2·centre + right of `rule` (Wolfram's numbering).
"""
function eca_step(cells::BitVector, rule::Integer)
    TODO()
end

"""
    eca_run(rule, init::BitVector, T) -> BitMatrix

Space-time diagram with `T + 1` rows: row 1 is `init`, row t+1 is the state after t steps.
"""
function eca_run(rule, init::BitVector, T)
    TODO()
end

"""
    lz76(s) -> Int

Lempel–Ziv (1976) complexity: the number of phrases in the exhaustive parsing of the sequence,
where each new phrase is the shortest word that has not appeared earlier (overlap allowed).
Example: 0001101001000101 parses as 0·001·10·100·1000·101, complexity 6.
"""
function lz76(s)
    TODO()
end

"""
    effective_information(T::AbstractMatrix) -> Float64

`T[i, j]` is the probability of moving from state i to state j (rows sum to 1). Intervene to set
the current state uniformly at random; effective information is the mutual information (bits)
between that intervention and the next state: the mean over rows of KL(row ‖ average row).
"""
function effective_information(T::AbstractMatrix)
    TODO()
end

"""
    coarse_grain(T, groups) -> Matrix{Float64}

Macro-level transition matrix for a partition of the micro states. `groups` is a vector of
vectors of micro indices. Entry (a, b) is the probability of landing in group b, averaged over
the micro states of group a taken as equally likely.
"""
function coarse_grain(T, groups)
    TODO()
end
