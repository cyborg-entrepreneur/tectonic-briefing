# Module 13 · Imprecise probability: deciding when no single prior is warranted
# Lesson: lessons/13_imprecise_probability.md      Check: check(13)
using LinearAlgebra

# A credal set is represented by its extreme points: a vector of probability vectors.
# Expectations are linear in the probabilities, so their minimum and maximum over the whole
# convex set are attained at those extreme points.

"""
    lower_expectation(payoffs, credal) -> Float64

The smallest expected payoff over the credal set.
"""
function lower_expectation(payoffs, credal)
    TODO()
end

"""
    upper_expectation(payoffs, credal) -> Float64
"""
function upper_expectation(payoffs, credal)
    TODO()
end

"""
    maxmin_choice(acts, credal) -> Int

Gilboa–Schmeidler maxmin expected utility: the index of the act (a payoff vector) with the
greatest lower expectation.
"""
function maxmin_choice(acts, credal)
    TODO()
end

"""
    ellsberg_credal() -> Vector{Vector{Float64}}

Ellsberg's urn: 30 red balls and 60 that are black or yellow in unknown proportion. Return the
two extreme points of the set of distributions over (red, black, yellow).
"""
function ellsberg_credal()
    TODO()
end

"""
    alpha_maxmin(payoffs, credal, α) -> Float64

Hurwicz / α-maxmin value: α times the lower expectation plus (1 − α) times the upper.
α = 1 is pure ambiguity aversion; α = 0 pure ambiguity seeking.
"""
function alpha_maxmin(payoffs, credal, α)
    TODO()
end

"""
    contaminated_lower(payoffs, p0, ε) -> Float64

Lower expectation over the ε-contamination neighbourhood {(1 − ε)·p0 + ε·q : q any distribution}.
It has a closed form; you do not need to enumerate anything.
"""
function contaminated_lower(payoffs, p0, ε)
    TODO()
end

"""
    posterior_bounds(lo, hi, like_h, like_not) -> (lower, upper)

Robust Bayes for a binary hypothesis. The prior P(H) is only known to lie in [lo, hi];
P(E|H) = `like_h` and P(E|¬H) = `like_not`. Return the range of the posterior P(H|E).
"""
function posterior_bounds(lo, hi, like_h, like_not)
    TODO()
end

# ── Dempster–Shafer belief functions ────────────────────────────────────────
# A mass function is a `Dict{Set{Int},Float64}`: mass assigned to *sets* of outcomes, summing to 1.

"""
    belief(m, A::Set{Int}) -> Float64

Total mass committed to subsets of `A`: the evidence that implies A.
"""
function belief(m, A::Set{Int})
    TODO()
end

"""
    plausibility(m, A::Set{Int}) -> Float64

Total mass on sets that intersect `A`: the evidence that does not rule A out.
"""
function plausibility(m, A::Set{Int})
    TODO()
end

"""
    dempster(m1, m2) -> (mass, conflict)

Dempster's rule of combination. Multiply masses pairwise and assign each product to the
intersection of the two sets; the mass landing on the empty set is the `conflict` K, and the
rest is renormalised by 1 − K.
"""
function dempster(m1, m2)
    TODO()
end
