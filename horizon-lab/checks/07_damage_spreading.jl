using Random, Statistics

exercise("7.1", "build and update a random Boolean network";
    hint = "`rand(rng, 1:N, N, K)` and `bitrand(rng, N, 2^K)`. In `update`, build the index with `idx |= Int(state[j]) << (k - 1)`.") do
    net = S.random_network(Xoshiro(1), 50, 3)
    @check size(net.inputs) == (50, 3)
    @check size(net.tables) == (50, 8)
    @check extrema(net.inputs) == (1, 50)
    # a hand-built network: node 1 = AND(1, 2), node 2 = XOR(1, 2)
    hand = S.BooleanNetwork([1 2; 1 2], BitMatrix([0 0 0 1; 0 1 1 0]))
    @check S.update(hand, BitVector([1, 1])) == BitVector([1, 0])
    @check S.update(hand, BitVector([1, 0])) == BitVector([0, 1])
    @check S.update(hand, BitVector([0, 0])) == BitVector([0, 0])
    # first input is the least significant bit: node 1 copies input 1, ignoring input 2
    lsb = S.BooleanNetwork([1 2; 1 2], BitMatrix([0 1 0 1; 0 0 1 1]))
    @check S.update(lsb, BitVector([1, 0])) == BitVector([1, 0])
    @check S.hamming(BitVector([1, 0, 1, 1]), BitVector([1, 1, 1, 0])) == 0.5
end

exercise("7.2", "the Derrida map";
    hint = "(1 − (1 − d)^K) / 2. Its slope at d = 0 is K/2: that is the whole phase diagram.") do
    @check S.derrida_map(0.0, 3) == 0.0
    @check S.derrida_map(1.0, 5) == 0.5
    @check S.derrida_map(0.1, 2) ≈ 0.095
    slope(K) = S.derrida_map(1e-6, K) / 1e-6
    @check isapprox(slope(1), 0.5; atol = 1e-4)
    @check isapprox(slope(2), 1.0; atol = 1e-4)
    @check isapprox(slope(4), 2.0; atol = 1e-4)
end

exercise("7.3", "the annealed theory against simulation";
    hint = "`randperm(rng, N)[1:m]` gives m distinct positions to flip. Draw a new network every trial.") do
    for (K, d) in ((2, 0.1), (3, 0.2), (5, 0.05))
        emp = S.derrida_empirical(Xoshiro(K), 2000, K, d)
        @check isapprox(emp, S.derrida_map(d, K); atol = 0.015)
    end
end

exercise("7.4", "ordered and chaotic regimes";
    hint = "Record the distance before the loop and after each joint update. `derrida_fixed_point` just iterates the map.") do
    @check S.derrida_fixed_point(1) < 1e-6
    @check isapprox(S.derrida_fixed_point(4), 0.4563; atol = 1e-3)
    # a single flipped bit can die out by chance even in the chaotic regime, so start from 20
    tr = S.damage_trajectory(Xoshiro(5), 2000, 4; steps = 60, flips = 20)
    @check length(tr) == 61
    @check tr[1] == 20 / 2000
    @check S.damage_trajectory(Xoshiro(1), 500, 3; steps = 3)[1] == 1 / 500
    @check isapprox(mean(tr[40:end]), S.derrida_fixed_point(4); atol = 0.06)
    frozen = mean(S.damage_trajectory(Xoshiro(s), 2000, 1; steps = 60, flips = 20)[end] for s in 1:10)
    @check frozen < 0.01
end
