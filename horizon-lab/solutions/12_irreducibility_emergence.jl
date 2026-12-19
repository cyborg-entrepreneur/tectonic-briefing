# Module 12 · Irreducibility and emergence: automata, compressibility, causal scale
# Lesson: lessons/12_irreducibility_emergence.md      Check: check(12)

"""
    eca_step(cells::BitVector, rule::Integer) -> BitVector

One step of an elementary cellular automaton with periodic boundaries. The new value of a cell
is bit number 4·left + 2·centre + right of `rule` (Wolfram's numbering).
"""
function eca_step(cells::BitVector, rule::Integer)
    #>>
    n = length(cells)
    new = falses(n)
    for i in 1:n
        l = cells[mod1(i - 1, n)]
        c = cells[i]
        r = cells[mod1(i + 1, n)]
        new[i] = (rule >> (4l + 2c + r)) & 1 == 1
    end
    return new
    #<<
end

"""
    eca_run(rule, init::BitVector, T) -> BitMatrix

Space-time diagram with `T + 1` rows: row 1 is `init`, row t+1 is the state after t steps.
"""
function eca_run(rule, init::BitVector, T)
    #>>
    out = falses(T + 1, length(init))
    cur = init
    out[1, :] = cur
    for t in 1:T
        cur = eca_step(cur, rule)
        out[t+1, :] = cur
    end
    return out
    #<<
end

"""
    lz76(s) -> Int

Lempel–Ziv (1976) complexity: the number of phrases in the exhaustive parsing of the sequence,
where each new phrase is the shortest word that has not appeared earlier (overlap allowed).
Example: 0001101001000101 parses as 0·001·10·100·1000·101, complexity 6.
"""
function lz76(s)
    #>>
    n = length(s)
    n == 0 && return 0
    c = 1          # the first symbol is the first phrase
    l = 1          # symbols parsed so far
    while l < n
        # longest match of s[l+1:…] starting anywhere in the parsed prefix (may run past l)
        best = 0
        for i in 1:l
            k = 0
            while l + k + 1 <= n && s[i+k] == s[l+k+1]
                k += 1
            end
            best = max(best, k)
        end
        c += 1
        l += best + 1
    end
    return c
    #<<
end

"""
    effective_information(T::AbstractMatrix) -> Float64

`T[i, j]` is the probability of moving from state i to state j (rows sum to 1). Intervene to set
the current state uniformly at random; effective information is the mutual information (bits)
between that intervention and the next state: the mean over rows of KL(row ‖ average row).
"""
function effective_information(T::AbstractMatrix)
    #>>
    n = size(T, 1)
    avg = vec(sum(T; dims = 1)) ./ n
    ei = 0.0
    for i in 1:n, j in axes(T, 2)
        p = T[i, j]
        p > 0 && (ei += p * log2(p / avg[j]))
    end
    return ei / n
    #<<
end

"""
    coarse_grain(T, groups) -> Matrix{Float64}

Macro-level transition matrix for a partition of the micro states. `groups` is a vector of
vectors of micro indices. Entry (a, b) is the probability of landing in group b, averaged over
the micro states of group a taken as equally likely.
"""
function coarse_grain(T, groups)
    #>>
    m = length(groups)
    M = zeros(m, m)
    for a in 1:m, b in 1:m
        M[a, b] = sum(T[i, j] for i in groups[a], j in groups[b]) / length(groups[a])
    end
    return M
    #<<
end
