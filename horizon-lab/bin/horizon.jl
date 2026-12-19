#!/usr/bin/env julia
# Command-line front end:  julia --project bin/horizon.jl <command> [module] [exercise]
using HorizonLab

usage() = println("""
  julia --project bin/horizon.jl status          progress across all modules
  julia --project bin/horizon.jl check 6         run the checks for module 6
  julia --project bin/horizon.jl hint 6 3        hint for exercise 6.3
  julia --project bin/horizon.jl lesson 6        print the lesson
  julia --project bin/horizon.jl reset 6         restore the blank exercise file
  julia --project bin/horizon.jl verify          run every check against the reference solutions
""")

function main(args)
    isempty(args) && return usage()
    cmd = args[1]
    num(i) = parse(Int, args[i])
    if cmd == "status"
        status()
    elseif cmd == "verify"
        r = status(; solutions = true)
        exit(r.passed == r.total ? 0 : 1)
    elseif cmd == "check" && length(args) >= 2
        check(num(2))
    elseif cmd == "hint" && length(args) >= 3
        hint(num(2), num(3))
    elseif cmd == "lesson" && length(args) >= 2
        lesson(num(2))
    elseif cmd == "reset" && length(args) >= 2
        reset!(num(2))
    else
        usage()
    end
end

main(ARGS)
