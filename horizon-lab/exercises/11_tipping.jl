# Module 11 · Tipping points: cascades, folds, hysteresis and early warning
# Lesson: lessons/11_tipping.md      Check: check(11)
using Random, Statistics

"""
    granovetter(thresholds) -> Int

Granovetter's threshold model. A person joins once the number already participating is at least
their threshold. Starting from nobody, iterate r ← #{thresholds ≤ r} to its fixed point and
return the final number of participants.
"""
function granovetter(thresholds)
    TODO()
end

# The normal form of a fold pair: dx/dt = −x³ + x + h.
"Drift of the bistable system (given)."
drift(x, h) = -x^3 + x + h

"""
    critical_h() -> Float64

The magnitude of the forcing at which two equilibria of `drift` merge and vanish
(where the local maximum of x³ − x touches h).
"""
function critical_h()
    TODO()
end

"""
    n_equilibria(h; lo=-3.0, hi=3.0, n=60_001) -> Int

Count the real roots of `drift(x, h)` by counting sign changes on a fine grid over [lo, hi].
"""
function n_equilibria(h; lo = -3.0, hi = 3.0, n = 60_001)
    TODO()
end

"""
    euler_maruyama(rng, hs; x0=-1.0, dt=0.01, σ=0.05) -> Vector{Float64}

Simulate dx = drift(x, h(t))·dt + σ·dW with one step per entry of `hs`, the forcing path.
Return the state after every step (same length as `hs`).
"""
function euler_maruyama(rng, hs; x0 = -1.0, dt = 0.01, σ = 0.05)
    TODO()
end

"""
    ar1(x) -> Float64

Lag-1 autocorrelation of a series (the correlation between x[1:end-1] and x[2:end]).
"""
function ar1(x)
    TODO()
end

"""
    rolling(f, x, w; step=w) -> Vector

Apply `f` to consecutive windows of length `w` starting at 1, 1+step, 1+2·step, …
(only complete windows).
"""
function rolling(f, x, w; step = w)
    TODO()
end

"""
    kendall_tau(y) -> Float64

Kendall rank correlation between a series and time: (concordant − discordant pairs) / total pairs.
The standard trend statistic for early-warning indicators.
"""
function kendall_tau(y)
    TODO()
end

"""
    hysteresis(hs; x0=-1.0, dt=0.01, relax=2_000) -> (up, down)

Deterministic sweep. Starting from `x0`, step through `hs` in order; at each value integrate
dx/dt = drift(x, h) for `relax` Euler steps and record x. Then go back through `hs` in reverse
the same way, continuing from where the upward sweep ended. Return both branches, each indexed
like `hs`.
"""
function hysteresis(hs; x0 = -1.0, dt = 0.01, relax = 2_000)
    TODO()
end
