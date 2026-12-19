using LinearAlgebra

exercise("6.1", "Lyapunov exponent of the logistic map";
    hint = "Iterate x = r·x·(1−x). After the burn-in accumulate `log(abs(r * (1 - 2x)))` *before* updating x, then divide by n.") do
    @check isapprox(S.lyap_logistic(4.0), log(2); atol = 0.01)
    @check S.lyap_logistic(3.2) < -0.5          # stable 2-cycle
    @check S.lyap_logistic(2.5) ≈ log(0.5)      # fixed point x* = 0.6, f′ = −0.5
    @check S.lyap_logistic(3.9) > 0.4
end

exercise("6.2", "a Runge–Kutta step";
    hint = "k1 = f(u); k2 = f(u + dt/2·k1); k3 = f(u + dt/2·k2); k4 = f(u + dt·k3); return u + dt/6·(k1 + 2k2 + 2k3 + k4).") do
    u = [1.0]
    for _ in 1:100
        u = S.rk4_step(x -> -x, u, 0.01)
    end
    @check isapprox(u[1], exp(-1); atol = 1e-9)
    w = [1.0, 0.0]
    for _ in 1:628
        w = S.rk4_step(x -> [x[2], -x[1]], w, 0.01)
    end
    @check isapprox(w[1], cos(6.28); atol = 1e-7)
end

exercise("6.3", "largest exponent of the Lorenz flow (Benettin)";
    hint = "Keep two states u and v. Every `renorm` steps: δ = v − u; d = norm(δ); acc += log(d/d0); v = u + (d0/d)·δ. Divide acc by steps·dt, not by the number of renormalisations.") do
    λ = S.lyap_benettin(S.lorenz, [1.0, 1.0, 1.0])
    @check isapprox(λ, 0.906; atol = 0.05)
    damped(u) = [-0.5 * u[1], -2.0 * u[2]]
    @check isapprox(S.lyap_benettin(damped, [1.0, 1.0]; burn = 0, steps = 4_000), -0.5; atol = 0.05)
end

exercise("6.4", "the predictability horizon";
    hint = "δ0·exp(λT) = Δ, so T = log(Δ/δ0)/λ. The gain from a `factor` improvement is log(factor)/λ.") do
    @check S.horizon(1.0, 1e-3, 1.0) ≈ log(1000)
    @check S.horizon(0.906, 1e-9, 1.0) ≈ log(1e9) / 0.906
    @check S.horizon_gain(0.906, 1000) ≈ log(1000) / 0.906
    # a millionfold better measurement only doubles the gain of a thousandfold one
    @check S.horizon_gain(2.0, 1e6) ≈ 2 * S.horizon_gain(2.0, 1e3)
end

exercise("6.5", "measure the horizon directly";
    hint = "Same two-trajectory loop as 6.3 without the pull-back: return `k * dt` the first time `norm(v - u) > Δ`.") do
    T = S.empirical_horizon(S.lorenz, [1.0, 1.0, 1.0], 1e-9, 1.0)
    predicted = log(1e9) / 0.906
    @check 0.5 * predicted < T < 1.6 * predicted
    T6 = S.empirical_horizon(S.lorenz, [1.0, 1.0, 1.0], 1e-6, 1.0)
    @check T6 < T
    @check S.empirical_horizon(u -> [-u[1]], [1.0], 1e-6, 1.0; maxsteps = 500) == Inf
end
