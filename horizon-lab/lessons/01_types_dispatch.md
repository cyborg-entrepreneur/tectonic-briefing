# 01 · Types and dispatch: the agent as a type

**Exercises:** `exercises/01_types_dispatch.jl` · **Check:** `check(1)`

## Why start here

In Python an agent is an object carrying its behaviour around in methods. In Julia an agent is
plain data, and behaviour lives in *functions that select a method from the types of all their
arguments*. That is multiple dispatch, and it changes how a model is organised: a strategy, a
kind of firm, a space, a scheduler each become a type, and the model's rules become a table of
methods indexed by combinations of those types. Adding a new kind of agent means adding
methods. Nothing existing is edited.

## The ideas

**Abstract and concrete types.** `abstract type Strategy end` declares a node in a hierarchy
that cannot be instantiated. `struct Explorer <: Strategy` is a concrete leaf. Methods written
for `Strategy` apply to every leaf; methods written for a leaf override them.

**Dispatch on several arguments.** `payoff(::Hawk, ::Dove)` is a different method from
`payoff(::Dove, ::Hawk)`. A game's payoff matrix is literally a method table. Compare the
visitor pattern this replaces in single-dispatch languages.

**Parametric types and the compiler.** Julia compiles a specialised version of each function
for each concrete combination of argument types. It can only do that if it knows the types
*inside* your structs. A field declared `strategy::Strategy` holds "some strategy", so every
use of it is resolved at run time. A field declared `strategy::S` in `Firm{S<:Strategy}` is
known exactly. The difference is commonly one to two orders of magnitude in an inner loop.

**Interfaces by convention.** Julia has no interface keyword. A type becomes iterable by
gaining `Base.iterate` methods, indexable through `Base.getindex`. Then `sum`, `map`,
generators, and comprehensions all work on it.

## Where this frame is weaker

A hierarchy of strategy types is rigid: an agent that *changes* strategy cannot change its
type parameter, so `Firm{Explorer}` is an explorer for life. Models with learning often want
strategy as data (a field holding parameters or an enum) and dispatch reserved for things that
are fixed for the run. Mixed populations also cost something: a `Vector{Firm}` with several
strategy types has an abstract element type again. Agents.jl's answer to this is in module 4.

## Push further

- Add an `Imitator <: Strategy` that copies the arm last chosen by a supplied neighbour. Which
  existing lines did you need to change?
- Use `@code_warntype strategy_of(LooseFirm(1, 1.0, Exploiter()))` and read the red.
- Find the Hawk–Dove equilibrium numerically for several `C` and confirm `p* = V/C`.

## References

- Bezanson, Edelman, Karpinski, Shah (2017). *Julia: a fresh approach to numerical computing.* SIAM Review 59(1).
- Julia manual: *Types*, *Methods*, *Performance tips*.
- Maynard Smith and Price (1973). *The logic of animal conflict.* Nature 246.
