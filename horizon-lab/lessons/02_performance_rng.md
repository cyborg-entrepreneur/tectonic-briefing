# 02 · Performance and randomness

**Exercises:** `exercises/02_performance_rng.jl` · **Check:** `check(2)`

## Why this matters for ABMs

Everything later in this course is statistical: ensembles of thousands of runs, sweeps over
parameters, twin experiments that differ by one bit. Two habits make that possible. Inner loops
that do not allocate make each run cheap. Randomness that is an explicit argument makes each
run reproducible, comparable and safe to parallelise.

## The ideas

**Type stability.** A function is type-stable when the type of its result follows from the
types of its arguments. `acc = 0` followed by `acc += x` for `Float64` data makes `acc` an
`Int` on the first pass and a `Float64` afterwards; the compiler has to carry a union. Start
with `zero(T)`.

**Allocation.** Every temporary array is a call into the memory manager and, later, work for
the garbage collector. Mutating functions (by convention named with `!`) that update state in
place are the idiom. `@allocated f(x)` measures bytes; `@time` reports both. Measure a second
call: the first includes compilation.

**The RNG is state, so pass it.** `rand()` reads and advances a hidden task-local generator.
Anything else in your program that draws a number changes your results. `rand(rng)` with
`rng = Xoshiro(seed)` cannot be disturbed. For replicates, derive seeds from one master seed.

**An exact result worth knowing.** In the unit-exchange wealth model with mean wealth $m$ and
indivisible units, the stationary distribution is geometric, $P(w = k) = (1-q)q^k$ with
$q = m/(1+m)$, whose Gini coefficient is $(1+m)/(1+2m)$. For $m = 1$ that is $2/3$. The
often-quoted value $1/2$ belongs to the continuous exponential law, reached only as
$m \to \infty$. The check in 2.4 tests the discrete value.

## Where this frame is weaker

Optimising before measuring wastes effort; most of a model's time is usually in one or two
functions. And bit-for-bit reproducibility is fragile across Julia versions: the stream
produced by `Xoshiro(1)` is not guaranteed stable between minor releases. If a result must be
reproducible for years, record the Julia version, or use the `StableRNGs` package.

## Push further

- Rerun `simulate` with every agent starting at wealth 20 and compare the Gini with
  $(1+m)/(1+2m)$.
- Write a version of `exchange!` that allocates on purpose and time both with `@time`.
- Why does `gini` call `sort` and not `sort!`? What would a caller lose?

## References

- Julia manual: *Performance tips*; *Random numbers*.
- Drăgulescu and Yakovenko (2000). *Statistical mechanics of money.* European Physical Journal B 17.
