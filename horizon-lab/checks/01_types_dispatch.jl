using Random

exercise("1.1", "a strategy hierarchy and `choose` by dispatch";
    hint = "Two one-line methods: `choose(::Exploiter, values, rng) = ...` and `choose(s::Explorer, values, rng) = ...`. `rand(rng, eachindex(values))` draws a uniform index.") do
    @check S.Exploiter <: S.Strategy
    @check S.Explorer <: S.Strategy
    @check isabstracttype(S.Strategy)
    @check fieldtype(S.Explorer, :ε) == Float64
    v = [0.1, 0.9, 0.3]
    rng = Xoshiro(1)
    @check S.choose(S.Exploiter(), v, rng) == 2
    @check S.choose(S.Explorer(0.0), v, rng) == 2
    picks = [S.choose(S.Explorer(1.0), v, rng) for _ in 1:3000]
    @check sort(unique(picks)) == [1, 2, 3]
    half = [S.choose(S.Explorer(0.5), v, rng) for _ in 1:6000]
    @check 0.6 < count(==(2), half) / 6000 < 0.73     # 0.5 + 0.5/3
    @check length(methods(S.choose)) >= 2
end

exercise("1.2", "a parametric agent whose fields are concretely typed";
    hint = "`mutable struct Firm{S<:Strategy} ... strategy::S end`. For `is_inferred`, `Base.return_types(f, argtypes)` returns a vector of possible return types.") do
    f = S.Firm(1, 10.0, S.Exploiter())
    @check f isa S.Firm{S.Exploiter}
    @check isconcretetype(fieldtype(S.Firm{S.Explorer}, :strategy))
    f.wealth += 1
    @check f.wealth == 11.0
    @check S.is_inferred(S.strategy_of, (S.Firm{S.Explorer},)) == true
    @check S.is_inferred(S.strategy_of, (S.LooseFirm,)) == false
    @check S.is_inferred(sqrt, (Float64,)) == true
end

exercise("1.3", "Hawk–Dove payoffs as a method table";
    hint = "`payoff(::Hawk, ::Dove; V=2.0, C=4.0) = V` and three siblings. `mean_payoff` mixes the two opponents with weights p_hawk and 1-p_hawk and forwards `kwargs...`.") do
    H, D = S.Hawk(), S.Dove()
    @check S.payoff(H, H) == -1.0
    @check S.payoff(H, D) == 2.0
    @check S.payoff(D, H) == 0.0
    @check S.payoff(D, D) == 1.0
    @check S.payoff(H, H; V = 4.0, C = 2.0) == 1.0
    # the mixed equilibrium is p = V/C: both strategies earn the same there
    @check S.mean_payoff(H, 0.5) ≈ S.mean_payoff(D, 0.5)
    @check S.mean_payoff(H, 0.2) > S.mean_payoff(D, 0.2)
    @check S.mean_payoff(H, 0.25; V = 1.0, C = 4.0) ≈ S.mean_payoff(D, 0.25; V = 1.0, C = 4.0)
end

exercise("1.4", "a Population that iterates";
    hint = "`Base.iterate(p::Population, state...) = iterate(p.agents, state...)` forwards both the one- and two-argument forms.") do
    pop = S.Population([S.Firm(i, Float64(i), S.Exploiter()) for i in 1:4])
    @check length(pop) == 4
    @check pop[3].id == 3
    @check [a.id for a in pop] == [1, 2, 3, 4]
    @check S.total_wealth(pop) == 10.0
    @check S.is_inferred(S.total_wealth, (typeof(pop),)) == true
end
