using Test, TextureLab, FileIO

@testset "write_plots creates the two PNGs" begin
    mktempdir() do dir
        f = TextureLab.Frame("f.png", fill(0.5, 16, 16))
        files = TextureLab.write_plots(f, TextureLab.Region[], dir)
        @test Set(basename.(files)) == Set(["sharpness.png", "annotated.png"])
        for p in files
            @test isfile(p)
            @test filesize(p) > 1000
        end
    end
end

@testset "the CLI writes report.md and metrics.json, and an empty dir is clean" begin
    mktempdir() do dir
        cli = joinpath(@__DIR__, "..", "bin", "texture-lab.jl")
        project = joinpath(@__DIR__, "..")
        empty = joinpath(dir, "empty"); mkpath(empty)
        @test success(`$(Base.julia_cmd()) --project=$project $cli --frames $empty --out $(joinpath(dir, "out0"))`)

        frames = joinpath(dir, "frames"); mkpath(frames)
        FileIO.save(joinpath(frames, "a.png"), fill(0.5, 16, 16))
        @test success(`$(Base.julia_cmd()) --project=$project $cli --frames $frames --out $(joinpath(dir, "out1"))`)
        @test isfile(joinpath(dir, "out1", "report.md"))
        @test isfile(joinpath(dir, "out1", "metrics.json"))
    end
end
