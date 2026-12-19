# Module 01 · Types and dispatch: the agent as a type
# Lesson: lessons/01_types_dispatch.md      Check: check(1)
using Random

# ── 1.1 A strategy hierarchy ────────────────────────────────────────────────
# Strategies form a small type hierarchy (given). Behaviour is attached by dispatch below.
abstract type Strategy end
struct Exploiter <: Strategy end
struct Explorer <: Strategy
    ε::Float64      # probability of a uniformly random choice
end

"""
    choose(s::Strategy, values, rng) -> Int

Index of the arm chosen. An `Exploiter` takes `argmax(values)`. An `Explorer` picks a uniformly
random index with probability `s.ε` and otherwise behaves as an `Exploiter`.
Write one method per strategy type; there should be no `if s isa ...` anywhere.
"""
function choose end
#>> top: write the two `choose` methods
choose(::Exploiter, values, rng) = argmax(values)
choose(s::Explorer, values, rng) = rand(rng) < s.ε ? rand(rng, eachindex(values)) : argmax(values)
#<<

# ── 1.2 A parametric agent ──────────────────────────────────────────────────
# `LooseFirm` stores its strategy in an abstractly-typed field, so the compiler cannot know
# what `firm.strategy` is and every call through it is a dynamic dispatch.
mutable struct LooseFirm
    id::Int
    wealth::Float64
    strategy::Strategy
end

# Define `mutable struct Firm{S<:Strategy}` with the same three fields, the strategy field typed `S`.
#>> top: define the parametric `Firm{S<:Strategy}`
mutable struct Firm{S<:Strategy}
    id::Int
    wealth::Float64
    strategy::S
end
#<<

"""
    is_inferred(f, argtypes::Tuple) -> Bool

`true` when Julia infers one concrete return type for `f` called with arguments of `argtypes`.
Use `Base.return_types` and `isconcretetype`.
"""
function is_inferred(f, argtypes::Tuple)
    #>>
    rts = Base.return_types(f, argtypes)
    return length(rts) == 1 && isconcretetype(only(rts))
    #<<
end

"The firm's strategy. One line. It is the *field type* that decides whether this is inferred."
strategy_of(f) = f.strategy

# ── 1.3 Double dispatch: a game as a method table ───────────────────────────
abstract type Animal end
struct Hawk <: Animal end
struct Dove <: Animal end

"""
    payoff(a::Animal, b::Animal; V=2.0, C=4.0) -> Float64

Payoff to `a` in the Hawk–Dove game: Hawk meets Hawk (V-C)/2, Hawk meets Dove V,
Dove meets Hawk 0, Dove meets Dove V/2. Four methods, no branching.
"""
function payoff end
#>> top: write the four `payoff` methods
payoff(::Hawk, ::Hawk; V = 2.0, C = 4.0) = (V - C) / 2
payoff(::Hawk, ::Dove; V = 2.0, C = 4.0) = V
payoff(::Dove, ::Hawk; V = 2.0, C = 4.0) = 0.0
payoff(::Dove, ::Dove; V = 2.0, C = 4.0) = V / 2
#<<

"""
    mean_payoff(a::Animal, p_hawk; kwargs...) -> Float64

Expected payoff to `a` against a population in which a fraction `p_hawk` play Hawk.
"""
function mean_payoff(a::Animal, p_hawk; kwargs...)
    #>>
    return p_hawk * payoff(a, Hawk(); kwargs...) + (1 - p_hawk) * payoff(a, Dove(); kwargs...)
    #<<
end

# ── 1.4 Your own collection type ────────────────────────────────────────────
"A population is a thin wrapper around a vector of agents."
struct Population{A}
    agents::Vector{A}
end

# Make `Population` behave like a collection by extending three Base functions:
# `Base.length(p)`, `Base.getindex(p, i)`, and `Base.iterate(p, state...)` (delegate to the vector).
#>> top: extend Base.length, Base.getindex and Base.iterate for Population
Base.length(p::Population) = length(p.agents)
Base.getindex(p::Population, i) = p.agents[i]
Base.iterate(p::Population, state...) = iterate(p.agents, state...)
#<<

"""
    total_wealth(p::Population) -> Float64

Sum of `a.wealth` over the population, written with a generator over `p` itself (not `p.agents`).
"""
function total_wealth(p::Population)
    #>>
    return sum(a.wealth for a in p)
    #<<
end
