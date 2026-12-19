using LinearAlgebra

exercise("13.1", "lower and upper expectations over a credal set";
    hint = "`minimum(dot(p, payoffs) for p in credal)`; the maximum is the mirror image.") do
    credal = [[0.2, 0.8], [0.6, 0.4]]
    @check S.lower_expectation([10.0, 0.0], credal) ≈ 2.0
    @check S.upper_expectation([10.0, 0.0], credal) ≈ 6.0
    @check S.lower_expectation([5.0, 5.0], credal) ≈ S.upper_expectation([5.0, 5.0], credal)
    # lower expectations are superadditive, not additive
    f, g = [10.0, 0.0], [0.0, 10.0]
    @check S.lower_expectation(f .+ g, credal) > S.lower_expectation(f, credal) + S.lower_expectation(g, credal)
end

exercise("13.2", "the Ellsberg pattern, which no single prior can produce";
    hint = "Extreme points: all 60 unknown balls yellow, or all black. `maxmin_choice` is an argmax over lower expectations.") do
    C = S.ellsberg_credal()
    @check length(C) == 2
    @check all(p -> sum(p) ≈ 1 && p[1] ≈ 1 / 3, C)
    red, black = [1.0, 0, 0], [0, 1.0, 0]
    red_or_yellow, black_or_yellow = [1.0, 0, 1.0], [0, 1.0, 1.0]
    @check S.maxmin_choice([red, black], C) == 1                       # bet on the known colour
    @check S.maxmin_choice([red_or_yellow, black_or_yellow], C) == 2   # and then reverse
    # every single prior in the set prefers the same side in both problems
    consistent = all(C) do p
        (dot(p, red) > dot(p, black)) == (dot(p, red_or_yellow) > dot(p, black_or_yellow))
    end
    @check consistent
end

exercise("13.3", "α-maxmin and ε-contamination";
    hint = "α·lower + (1 − α)·upper. For contamination the adversary puts all of its ε on the worst outcome: (1 − ε)·E_p0 + ε·min(payoffs).") do
    credal = [[0.2, 0.8], [0.6, 0.4]]
    f = [10.0, 0.0]
    @check S.alpha_maxmin(f, credal, 1.0) ≈ 2.0
    @check S.alpha_maxmin(f, credal, 0.0) ≈ 6.0
    @check S.alpha_maxmin(f, credal, 0.5) ≈ 4.0
    p0, pay, ε = [0.5, 0.3, 0.2], [4.0, -1.0, 2.0], 0.1
    vertices = [(1 - ε) .* p0 .+ ε .* e for e in ([1.0, 0, 0], [0, 1.0, 0], [0, 0, 1.0])]
    @check S.contaminated_lower(pay, p0, ε) ≈ S.lower_expectation(pay, vertices)
    @check S.contaminated_lower(pay, p0, 0.0) ≈ dot(p0, pay)
    @check S.contaminated_lower(pay, p0, 1.0) ≈ -1.0
end

exercise("13.4", "robust Bayesian updating";
    hint = "The posterior p·L₁ / (p·L₁ + (1 − p)·L₀) is increasing in the prior p, so the bounds are the images of the endpoints.") do
    lo, hi = S.posterior_bounds(0.2, 0.6, 0.9, 0.3)
    @check lo ≈ 0.18 / (0.18 + 0.24)
    @check hi ≈ 0.54 / (0.54 + 0.12)
    a, b = S.posterior_bounds(0.2, 0.6, 0.5, 0.5)
    @check (a, b) == (0.2, 0.6)                    # uninformative evidence leaves the interval alone
    # evidence shrinks the interval when it is strong; vacuous priors never recover
    s = S.posterior_bounds(0.2, 0.6, 0.99, 0.001)
    @check s[2] - s[1] < 0.01
    @check S.posterior_bounds(0.0, 1.0, 0.9, 0.3) == (0.0, 1.0)
end

exercise("13.5", "belief and plausibility";
    hint = "Belief sums mass over focal sets B ⊆ A; plausibility over focal sets with B ∩ A ≠ ∅. Give `sum` an `init = 0.0` so empty sums work.") do
    m = Dict(Set([1]) => 0.5, Set([1, 2]) => 0.3, Set([1, 2, 3]) => 0.2)
    @check S.belief(m, Set([1])) ≈ 0.5
    @check S.plausibility(m, Set([1])) ≈ 1.0
    @check S.belief(m, Set([2])) ≈ 0.0
    @check S.plausibility(m, Set([2])) ≈ 0.5
    @check S.belief(m, Set([1, 2])) ≈ 0.8
    @check S.plausibility(m, Set([3])) ≈ 0.2
    # Bel(A) = 1 − Pl(not A)
    @check S.belief(m, Set([1, 2])) ≈ 1 - S.plausibility(m, Set([3]))
end

exercise("13.6", "Dempster's rule and Zadeh's objection";
    hint = "Double loop over both mass functions; `intersect(B, C)`; accumulate conflict when the intersection is empty; divide what remains by 1 − K.") do
    m1 = Dict(Set([1, 2]) => 0.6, Set([1, 2, 3]) => 0.4)
    m2 = Dict(Set([2, 3]) => 0.7, Set([1, 2, 3]) => 0.3)
    r = S.dempster(m1, m2)
    @check r.conflict ≈ 0.0
    @check r.mass[Set([2])] ≈ 0.42
    @check r.mass[Set([1, 2])] ≈ 0.18
    @check r.mass[Set([2, 3])] ≈ 0.28
    @check r.mass[Set([1, 2, 3])] ≈ 0.12
    # two experts each almost sure of different diagnoses, both nearly excluding the third
    d1 = Dict(Set([1]) => 0.99, Set([2]) => 0.01)
    d2 = Dict(Set([3]) => 0.99, Set([2]) => 0.01)
    z = S.dempster(d1, d2)
    @check z.conflict ≈ 0.9999
    @check z.mass[Set([2])] ≈ 1.0                  # certainty in what both thought nearly impossible
end
