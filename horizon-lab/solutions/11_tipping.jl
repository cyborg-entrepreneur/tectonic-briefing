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
    #>>
    r = 0
    while true
        r2 = count(<=(r), thresholds)
        r2 == r && return r
        r = r2
    end
    #<<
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
    #>>
    return 2 / (3 * sqrt(3))
    #<<
end

"""
    n_equilibria(h; lo=-3.0, hi=3.0, n=60_001) -> Int

Count the real roots of `drift(x, h)` by counting sign changes on a fine grid over [lo, hi].
"""
function n_equilibria(h; lo = -3.0, hi = 3.0, n = 60_001)
    #>>
    xs = range(lo, hi; length = n)
    c = 0
    prev = drift(first(xs), h)
    for x in Iterators.drop(xs, 1)
        cur = drift(x, h)
        (prev > 0) != (cur > 0) && (c += 1)
        prev = cur
    end
    return c
    #<<
end

"""
    euler_maruyama(rng, hs; x0=-1.0, dt=0.01, σ=0.05) -> Vector{Float64}

Simulate dx = drift(x, h(t))·dt + σ·dW with one step per entry of `hs`, the forcing path.
Return the state after every step (same length as `hs`).
"""
function euler_maruyama(rng, hs; x0 = -1.0, dt = 0.01, σ = 0.05)
    #>>
    x = Vector{Float64}(undef, length(hs))
    cur = x0
    sq = sqrt(dt)
    for (t, h) in enumerate(hs)
        cur += drift(cur, h) * dt + σ * sq * randn(rng)
        x[t] = cur
    end
    return x
    #<<
end

"""
    ar1(x) -> Float64

Lag-1 autocorrelation of a series (the correlation between x[1:end-1] and x[2:end]).
"""
function ar1(x)
    #>>
    return cor(@view(x[1:end-1]), @view(x[2:end]))
    #<<
end

"""
    rolling(f, x, w; step=w) -> Vector

Apply `f` to consecutive windows of length `w` starting at 1, 1+step, 1+2·step, …
(only complete windows).
"""
function rolling(f, x, w; step = w)
    #>>
    return [f(@view x[i:i+w-1]) for i in 1:step:length(x)-w+1]
    #<<
end

"""
    kendall_tau(y) -> Float64

Kendall rank correlation between a series and time: (concordant − discordant pairs) / total pairs.
The standard trend statistic for early-warning indicators.
"""
function kendall_tau(y)
    #>>
    n = length(y)
    s = 0
    for i in 1:n-1, j in i+1:n
        s += sign(y[j] - y[i])
    end
    return s / (n * (n - 1) / 2)
    #<<
end

"""
    hysteresis(hs; x0=-1.0, dt=0.01, relax=2_000) -> (up, down)

Deterministic sweep. Starting from `x0`, step through `hs` in order; at each value integrate
dx/dt = drift(x, h) for `relax` Euler steps and record x. Then go back through `hs` in reverse
the same way, continuing from where the upward sweep ended. Return both branches, each indexed
like `hs`.
"""
function hysteresis(hs; x0 = -1.0, dt = 0.01, relax = 2_000)
    #>>
    function settle(x, h)
        for _ in 1:relax
            x += drift(x, h) * dt
        end
        return x
    end
    up = similar(collect(hs), Float64)
    down = similar(up)
    x = x0
    for (i, h) in enumerate(hs)
        x = settle(x, h)
        up[i] = x
    end
    for i in length(hs):-1:1
        x = settle(x, hs[i])
        down[i] = x
    end
    return (up = up, down = down)
    #<<
end
