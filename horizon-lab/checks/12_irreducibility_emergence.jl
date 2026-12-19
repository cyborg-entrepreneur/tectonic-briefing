single(n) = (v = falses(n); v[n÷2+1] = true; v)

exercise("12.1", "elementary cellular automata";
    hint = "Neighbourhood index = 4·left + 2·centre + right (Bools promote to Int). The new cell is `(rule >> index) & 1 == 1`. Wrap with `mod1`.") do
    @check S.eca_step(BitVector([0, 1, 0, 0, 0]), 90) == BitVector([1, 0, 1, 0, 0])
    @check S.eca_step(BitVector([1, 0, 0, 0, 0]), 90) == BitVector([0, 1, 0, 0, 1])   # periodic
    @check S.eca_step(BitVector([0, 0, 1, 0, 0]), 30) == BitVector([0, 1, 1, 1, 0])
    @check S.eca_step(BitVector([0, 1, 1, 0, 1]), 204) == BitVector([0, 1, 1, 0, 1])  # identity rule
    D = S.eca_run(30, single(201), 20)
    @check size(D) == (21, 201)
    @check D[1, :] == single(201)
    # centre column of rule 30 (OEIS A051023)
    @check Int.(D[:, 101]) == [1, 1, 0, 1, 1, 1, 0, 0, 1, 1, 0, 0, 0, 1, 0, 1, 1, 0, 0, 1, 0]
    R = S.eca_run(90, single(129), 64)
    @check count(R[33, :]) == 2                  # rule 90 at t = 2^k: two cells alive
    @check count(R[32, :]) == 32                 # and at t = 2^k − 1: a full row of the Sierpiński triangle
end

exercise("12.2", "Lempel–Ziv complexity";
    hint = "Keep `l` = symbols parsed. Find the longest k such that s[l+1:l+k] equals s[i:i+k−1] for some start i ≤ l (the copy may overlap the new phrase). The phrase is that match plus one fresh symbol: c += 1; l += k + 1.") do
    bits(str) = [ch == '1' for ch in str]
    @check S.lz76(bits("0001101001000101")) == 6
    @check S.lz76(bits("0")) == 1
    @check S.lz76(bits("0000000000")) == 2
    @check S.lz76(bits("01010101010101")) == 3
    n = 3000
    r30 = S.eca_run(30, single(2 * n + 1), n - 1)[:, n+1]
    periodic = repeat([true, false, false], n ÷ 3)
    random_like = n / log2(n)
    @check S.lz76(periodic) < 10
    @check S.lz76(r30) > 0.8 * random_like       # a deterministic rule whose output will not compress
end

exercise("12.3", "effective information of a transition matrix";
    hint = "avg = column means. EI = (1/n)·Σᵢ Σⱼ T[i,j]·log2(T[i,j]/avg[j]), skipping zero entries.") do
    I4 = [1.0 0 0 0; 0 1 0 0; 0 0 1 0; 0 0 0 1]
    @check S.effective_information(I4) ≈ 2.0
    @check S.effective_information(fill(0.25, 4, 4)) ≈ 0.0
    @check S.effective_information([0.0 1.0; 0.0 1.0]) ≈ 0.0      # fully degenerate
    @check S.effective_information([0.5 0.5 0 0; 0.5 0.5 0 0; 0 0 0.5 0.5; 0 0 0.5 0.5]) ≈ 1.0
end

exercise("12.4", "a macro scale that does more causal work than the micro";
    hint = "M[a, b] = sum of T[i, j] over i in groups[a] and j in groups[b], divided by the size of group a.") do
    T = zeros(8, 8)
    T[1:7, 1:7] .= 1 / 7                          # seven states wander among themselves
    T[8, 8] = 1.0                                 # one state stays put
    micro = S.effective_information(T)
    @check isapprox(micro, (7 * log2(8 / 7) + 3) / 8; atol = 1e-10)
    M = S.coarse_grain(T, [collect(1:7), [8]])
    @check M ≈ [1.0 0.0; 0.0 1.0]
    @check S.effective_information(M) ≈ 1.0
    @check S.effective_information(M) > micro    # "causal emergence"
    # a bad partition destroys information instead
    B = S.coarse_grain(T, [collect(1:4), collect(5:8)])
    @check all(isapprox.(sum(B; dims = 2), 1.0))
    @check S.effective_information(B) < micro
end
