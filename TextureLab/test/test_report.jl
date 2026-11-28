using Test, TextureLab, Statistics
include("fixture.jl")

@testset "soft_mask flags a flat patch in a sharp field, not a uniform blur" begin
    s = TextureLab.sharpness(TextureLab.Frame("p", patchfield()))
    @test any(TextureLab.soft_mask(s; threshold = 0.3 * maximum(s))[9:12, 9:12])
    uniform = TextureLab.sharpness(TextureLab.Frame("u", fill(0.5, 20, 20)))
    @test !any(TextureLab.soft_mask(uniform; threshold = 0.1))
end

@testset "a smoothly blurred edge produces no findings at defaults" begin
    r = TextureLab.analyse([TextureLab.Frame("blur.png", blurfield())])
    @test r["seams"] == 0
    @test r["soft_patches"] == 0
end

@testset "analyse summarises a flat field" begin
    r = TextureLab.analyse([TextureLab.Frame("a.png", fill(0.5, 16, 16))])
    @test r["frames"] == 1
    @test r["seams"] == 0
    @test r["soft_patches"] == 0
    @test isempty(r["findings"])
end

@testset "analyse finds the step field's seam" begin
    r = TextureLab.analyse([TextureLab.Frame("step.png", stepfield())])
    @test r["seams"] >= 1
    @test any(f.kind == :seam for f in r["findings"])
end

@testset "render_report names the numbers it measured" begin
    r = TextureLab.analyse([TextureLab.Frame("a.png", fill(0.5, 16, 16))])
    io = IOBuffer()
    TextureLab.render_report(r, io)
    text = String(take!(io))
    @test occursin("frames", text)
    @test occursin("seams", text)
    @test occursin("soft", text)
end
