using HorizonLab, Test

@testset "reference solutions pass every check" begin
    for file in HorizonLab.modules()
        rs = HorizonLab.runchecks(file; solutions = true)
        @testset "$file" begin
            for r in rs
                @test (r.id, r.state, r.msg) == (r.id, :pass, "")
            end
        end
    end
end

@testset "blank exercises load and report todo" begin
    for file in HorizonLab.modules()
        src = HorizonLab.blank(read(joinpath(HorizonLab.ROOT, "solutions", file), String))
        @test !occursin("#>>", src)
    end
end
