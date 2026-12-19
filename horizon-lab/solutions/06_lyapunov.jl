# Module 06 · Sensitive dependence: Lyapunov exponents and the predictability horizon
# Lesson: lessons/06_lyapunov.md      Check: check(6)
using LinearAlgebra

"""
    lyap_logistic(r; n=100_000, burn=1_000, x0=0.3) -> Float64

Lyapunov exponent of the logistic map x ↦ r·x·(1−x): after discarding `burn` iterates,
the average of log|f′(x)| = log|r·(1 − 2x)| over `n` iterates.
"""
function lyap_logistic(r; n = 100_000, burn = 1_000, x0 = 0.3)
    #>>
    x = x0
    for _ in 1:burn
        x = r * x * (1 - x)
    end
    acc = 0.0
    for _ in 1:n
        acc += log(abs(r * (1 - 2x)))
        x = r * x * (1 - x)
    end
    return acc / n
    #<<
end

"Right-hand side of the Lorenz system (given)."
lorenz(u; σ = 10.0, ρ = 28.0, β = 8 / 3) = [σ * (u[2] - u[1]), u[1] * (ρ - u[3]) - u[2], u[1] * u[2] - β * u[3]]

"""
    rk4_step(f, u, dt)

One classical fourth-order Runge–Kutta step for the autonomous system u′ = f(u).
"""
function rk4_step(f, u, dt)
    #>>
    k1 = f(u)
    k2 = f(u + dt / 2 * k1)
    k3 = f(u + dt / 2 * k2)
    k4 = f(u + dt * k3)
    return u + dt / 6 * (k1 + 2k2 + 2k3 + k4)
    #<<
end

"""
    lyap_benettin(f, u0; dt=0.01, burn=2_000, steps=100_000, renorm=10, d0=1e-8) -> Float64

Largest Lyapunov exponent of the flow u′ = f(u) by the two-trajectory method of Benettin et al.
Integrate `burn` steps to reach the attractor. Start a companion at distance `d0`
(perturb the first coordinate). Every `renorm` steps: measure the separation `d`, add
`log(d / d0)` to a running sum, and pull the companion back to distance `d0` along the current
separation direction. Return the sum divided by the total integration time `steps * dt`.
"""
function lyap_benettin(f, u0; dt = 0.01, burn = 2_000, steps = 100_000, renorm = 10, d0 = 1e-8)
    #>>
    u = float.(u0)
    for _ in 1:burn
        u = rk4_step(f, u, dt)
    end
    v = copy(u)
    v[1] += d0
    acc = 0.0
    for k in 1:steps
        u = rk4_step(f, u, dt)
        v = rk4_step(f, v, dt)
        if k % renorm == 0
            δ = v - u
            d = norm(δ)
            acc += log(d / d0)
            v = u + (d0 / d) * δ
        end
    end
    return acc / (steps * dt)
    #<<
end

"""
    horizon(λ, δ0, Δ) -> Float64

Predictability horizon: the time for an initial error `δ0` growing as δ0·exp(λt) to reach
the tolerance `Δ`.
"""
function horizon(λ, δ0, Δ)
    #>>
    return log(Δ / δ0) / λ
    #<<
end

"""
    horizon_gain(λ, factor) -> Float64

Extra forecast time bought by making the initial measurement `factor` times more precise.
"""
function horizon_gain(λ, factor)
    #>>
    return log(factor) / λ
    #<<
end

"""
    empirical_horizon(f, u0, δ0, Δ; dt=0.01, burn=2_000, maxsteps=10^6) -> Float64

Integrate `burn` steps, then run two copies whose first coordinates differ by `δ0` with no
renormalisation, and return the first time at which their distance exceeds `Δ`
(or `Inf` if it never does within `maxsteps`).
"""
function empirical_horizon(f, u0, δ0, Δ; dt = 0.01, burn = 2_000, maxsteps = 10^6)
    #>>
    u = float.(u0)
    for _ in 1:burn
        u = rk4_step(f, u, dt)
    end
    v = copy(u)
    v[1] += δ0
    for k in 1:maxsteps
        u = rk4_step(f, u, dt)
        v = rk4_step(f, v, dt)
        norm(v - u) > Δ && return k * dt
    end
    return Inf
    #<<
end
