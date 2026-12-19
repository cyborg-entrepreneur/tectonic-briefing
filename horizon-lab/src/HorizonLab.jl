"""
HorizonLab — a test-driven training ground for Julia agent-based modelling and
the mathematics of uncertainty and the limits of predictability.

    using HorizonLab
    status()        # where am I?
    lesson(6)       # read the theory for module 6
    check(6)        # run the checks against exercises/06_*.jl
    hint(6, 3)      # a nudge for exercise 6.3
    reset!(6)       # restore the blank exercise file (your work is backed up)
"""
module HorizonLab

using Printf

export TODO, check, status, hint, lesson, reset!, exercise, @check

const ROOT = normpath(joinpath(@__DIR__, ".."))

struct NotImplemented <: Exception end
"Placeholder body. Replace it with your implementation."
TODO() = throw(NotImplemented())

struct CheckFailed <: Exception
    msg::String
end

struct Result
    id::String
    title::String
    state::Symbol      # :pass, :todo, :fail, :error
    msg::String
    hint::String
end

const RESULTS = Result[]

short(x) = (s = repr(x; context = :limit => true); length(s) > 160 ? first(s, 160) * "…" : s)

const COMPARISONS = (:(==), :≈, :<, :<=, :>, :>=, :≤, :≥, :!=, :≠, :∈, :⊆, :(===))

"""
    @check expr

Assert that `expr` is `true`. For a comparison `a op b` both sides are shown on failure.
"""
macro check(ex)
    src = replace(string(Base.remove_linenums!(deepcopy(ex))), "var\"end\"" => "end")
    if ex isa Expr && ex.head == :call && length(ex.args) == 3 && ex.args[1] in COMPARISONS
        op, a, b = ex.args
        return quote
            local l = $(esc(a))
            local r = $(esc(b))
            $(esc(op))(l, r) === true ||
                throw(CheckFailed(string($src, "\n        left:  ", short(l), "\n        right: ", short(r))))
            nothing
        end
    end
    return quote
        $(esc(ex)) === true || throw(CheckFailed($src))
        nothing
    end
end

rootcause(e) = e
rootcause(e::TaskFailedException) = rootcause(e.task.exception)
rootcause(e::CompositeException) = rootcause(first(e.exceptions))
rootcause(e::LoadError) = rootcause(e.error)

"""
    exercise(f, id, title; hint="")

Run one exercise's checks. Used inside the files in `checks/`.
"""
function exercise(f, id::AbstractString, title::AbstractString; hint::AbstractString = "")
    state, msg = :pass, ""
    try
        f()
    catch err
        e = rootcause(err)
        if e isa NotImplemented
            state = :todo
        elseif e isa UndefVarError
            state, msg = :todo, "not defined yet: $(e.var)"
        elseif e isa MethodError && e.f isa Function && isempty(methods(e.f))
            state, msg = :todo, "no methods yet for $(e.f)"
        elseif e isa CheckFailed
            state, msg = :fail, e.msg
        else
            state = :error
            msg = first(split(sprint(showerror, e), '\n'))
        end
    end
    push!(RESULTS, Result(id, title, state, msg, hint))
    return state
end

# ── locating modules ────────────────────────────────────────────────────────

function modules()
    fs = filter(f -> occursin(r"^\d\d_.*\.jl$", f), readdir(joinpath(ROOT, "checks")))
    return sort(fs)
end

function find(n::Integer)
    pre = @sprintf("%02d_", n)
    i = findfirst(startswith(pre), modules())
    i === nothing && error("there is no module $n; run status() to see the list")
    return modules()[i]
end

modname(file) = replace(file[4:end-3], "_" => " ")

# ── running ─────────────────────────────────────────────────────────────────

function load(path)
    m = Module(:Exercise)
    Core.eval(m, :(using HorizonLab: TODO))
    Core.eval(m, :(include(p) = Base.include($m, p)))
    Base.include(m, path)
    return m
end

function runchecks(file; solutions::Bool = false)
    empty!(RESULTS)
    src = joinpath(ROOT, solutions ? "solutions" : "exercises", file)
    local S
    try
        S = load(src)
    catch err
        e = rootcause(err)
        push!(RESULTS, Result("load", "loading $(relpath(src, ROOT))", :error,
            first(split(sprint(showerror, e), '\n')), "The file must load without errors before any check can run."))
        return copy(RESULTS)
    end
    c = Module(:Checks)
    Core.eval(c, :(using HorizonLab: exercise, @check))
    Core.eval(c, :(const S = $S))
    Base.include(c, joinpath(ROOT, "checks", file))
    return copy(RESULTS)
end

const MARK = Dict(:pass => "✓", :todo => "·", :fail => "✗", :error => "!")
const COLOR = Dict(:pass => :green, :todo => :light_black, :fail => :red, :error => :magenta)

"""
    check(n; solutions=false)

Run the checks for module `n` against your file in `exercises/`
(or against the reference in `solutions/`).
"""
function check(n::Integer; solutions::Bool = false, io::IO = stdout)
    file = find(n)
    rs = runchecks(file; solutions)
    println(io)
    printstyled(io, @sprintf("  Module %02d · %s\n", n, modname(file)); bold = true)
    for r in rs
        printstyled(io, "  ", MARK[r.state], " "; color = COLOR[r.state], bold = true)
        println(io, rpad(r.id, 6), r.title)
        isempty(r.msg) || printstyled(io, "        ", r.msg, "\n"; color = COLOR[r.state])
    end
    np = count(r -> r.state == :pass, rs)
    println(io)
    if np == length(rs)
        printstyled(io, "  All $(np) checks pass. Read the “Push further” section of the lesson, then move on.\n"; color = :green)
    else
        nxt = rs[findfirst(r -> r.state != :pass, rs)]
        println(io, "  $(np)/$(length(rs)) passing. Next: $(nxt.id) — hint($(n), $(last(split(nxt.id, '.')))) if you want a nudge.")
    end
    println(io)
    return rs
end

"""
    status(; solutions=false)

Progress table across every module.
"""
function status(; solutions::Bool = false, io::IO = stdout)
    println(io)
    printstyled(io, "  HorizonLab\n\n"; bold = true)
    total = passed = 0
    for file in modules()
        rs = runchecks(file; solutions)
        np = count(r -> r.state == :pass, rs)
        total += length(rs); passed += np
        bar = join(MARK[r.state] for r in rs)
        col = np == length(rs) ? :green : np == 0 ? :light_black : :yellow
        printstyled(io, @sprintf("  %s  %-28s %2d/%-2d  %s\n", file[1:2], modname(file), np, length(rs), bar); color = col)
    end
    println(io, "\n  $passed of $total exercises passing.\n")
    return (; passed, total)
end

"""
    hint(n, k)

Print the hint for exercise `n.k`.
"""
function hint(n::Integer, k::Integer; io::IO = stdout)
    rs = runchecks(find(n))
    i = findfirst(r -> r.id == "$n.$k", rs)
    i === nothing && error("no exercise $n.$k")
    println(io, "\n  $(rs[i].id) $(rs[i].title)\n  ", isempty(rs[i].hint) ? "(no hint recorded)" : rs[i].hint, "\n")
    return nothing
end

"""
    lesson(n)

Print the lesson text for module `n` (the Markdown also renders on GitHub and in any editor preview).
"""
function lesson(n::Integer; io::IO = stdout)
    path = joinpath(ROOT, "lessons", replace(find(n), ".jl" => ".md"))
    println(io, read(path, String))
    println(io, "\n  [", path, "]")
    return nothing
end

# ── exercise files are generated from the solutions ─────────────────────────

"""
Turn a solution file into a blank exercise: every region between a line `#>>` and a line `#<<`
becomes `TODO()`; a region opened with `#>> top: text` becomes a `# TODO: text` comment
(for definitions that must live at top level, such as structs).
"""
function blank(src::AbstractString)
    out = String[]
    skipping = false
    for line in split(src, '\n')
        s = strip(line)
        if startswith(s, "#>>")
            indent = line[1:findfirst('#', line)-1]
            rest = strip(s[4:end])
            if startswith(rest, "top:")
                push!(out, indent * "# TODO: " * strip(rest[5:end]))
            else
                push!(out, indent * "TODO()")
            end
            skipping = true
        elseif startswith(s, "#<<")
            skipping = false
        elseif !skipping
            push!(out, String(line))
        end
    end
    return join(out, '\n')
end

"""
    reset!(n)

Regenerate the blank exercise file for module `n`. Existing work is copied to `exercises/.backup/` first.
"""
function reset!(n::Integer)
    file = find(n)
    generate(file; force = true)
    println("  reset exercises/$file")
end

function generate(file; force::Bool = false)
    dst = joinpath(ROOT, "exercises", file)
    if isfile(dst)
        force || return false
        bdir = joinpath(ROOT, "exercises", ".backup")
        mkpath(bdir)
        cp(dst, joinpath(bdir, replace(file, ".jl" => "." * string(round(Int, time())) * ".jl")); force = true)
    end
    write(dst, blank(read(joinpath(ROOT, "solutions", file), String)))
    return true
end

generate_all(; force::Bool = false) = [f => generate(f; force) for f in modules()]

end # module
