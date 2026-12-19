using Agents, Random, Statistics

exercise("4.1", "a StandardABM without space";
    hint = "`StandardABM(Trader; agent_step! = trade!, rng = Xoshiro(seed), scheduler = Schedulers.Randomly())`, then `add_agent!(model; wealth = 1)` in a loop.") do
    m = S.wealth_model(; n = 150, seed = 3)
    @check nagents(m) == 150
    @check all(a.wealth == 1 for a in allagents(m))
    step!(m, 40)
    @check abmtime(m) == 40
    @check sum(a.wealth for a in allagents(m)) == 150
    @check maximum(a.wealth for a in allagents(m)) > 2
    m2 = S.wealth_model(; n = 150, seed = 3); step!(m2, 40)
    @check [a.wealth for a in allagents(m2)] == [a.wealth for a in allagents(m)]
end

exercise("4.2", "collect a model-level series with run!";
    hint = "`_, mdf = run!(model, steps; mdata = [model_gini])`; the column is named after the function: `mdf.model_gini`.") do
    g = S.gini_series(S.wealth_model(; n = 500, seed = 2), 150)
    @check length(g) == 151
    @check g[1] == 0.0
    @check 0.6 < g[end] < 0.72        # geometric law, Gini → 2/3
    @check g[2] < g[end]
end

exercise("4.3", "Schelling on a GridSpaceSingle";
    hint = "`space = GridSpaceSingle((L, L); periodic = false)`; pass `properties = (min_same = min_same,)`. In `settle!`, loop `for nb in nearby_agents(agent, model)`.") do
    m = S.schelling_model(; L = 20, n = 320, min_same = 3, seed = 4)
    @check nagents(m) == 320
    @check count(a -> a.group == 1, allagents(m)) == 160
    @check m.min_same == 3
    h = S.happy_series(m, 30)
    @check length(h) == 31
    @check h[1] == 0.0                # nobody has been evaluated yet
    @check h[end] > 0.9
    @check length(unique(a.pos for a in allagents(m))) == 320
end

exercise("4.4", "an ensemble over seeds";
    hint = "`map(seeds) do s ... end`: build, `step!(m, steps)`, return `model_gini(m)`.") do
    gs = S.final_ginis(1:6; n = 300, steps = 120)
    @check length(gs) == 6
    @check minimum(gs) > 0.58
    @check maximum(gs) < 0.74
    @check length(unique(gs)) > 1
    @check gs == S.final_ginis(1:6; n = 300, steps = 120)
end
