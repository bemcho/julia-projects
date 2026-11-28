using Test, TextureLab, FileIO

@testset "load_frame reads a PNG to 0..1 grayscale" begin
    mktempdir() do dir
        path = joinpath(dir, "f.png")
        FileIO.save(path, Float64[0.0 0.25; 0.5 1.0])
        f = TextureLab.load_frame(path)
        @test f.name == "f.png"
        @test size(f.gray) == (2, 2)
        @test f.gray ≈ Float64[0.0 0.25; 0.5 1.0] atol = 0.05
    end
end

@testset "load_frames returns sorted PNGs, each at its own size" begin
    mktempdir() do dir
        FileIO.save(joinpath(dir, "b.png"), fill(0.5, 2, 2))
        FileIO.save(joinpath(dir, "a.png"), fill(0.5, 3, 4))
        fs = TextureLab.load_frames(dir)
        @test [f.name for f in fs] == ["a.png", "b.png"]
        @test size(fs[1].gray) == (3, 4)
        @test size(fs[2].gray) == (2, 2)
    end
end

@testset "load_config returns defaults and honours overrides" begin
    mktempdir() do dir
        d = TextureLab.load_config(joinpath(dir, "missing.json"))
        @test d["seam_threshold"] isa Number && d["seam_threshold"] > 0
        @test d["soft_threshold"] isa Number && d["soft_threshold"] > 0
        write(joinpath(dir, "config.json"),
              "{\"seam_threshold\": 0.5, \"soft_threshold\": 0.25}")
        c = TextureLab.load_config(joinpath(dir, "config.json"))
        @test c["seam_threshold"] == 0.5
        @test c["soft_threshold"] == 0.25
    end
end
