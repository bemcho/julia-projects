using Test, TextureLab, Statistics
include("fixture.jl")

@testset "sharpness is zero on a constant and positive on detail" begin
    @test all(iszero, TextureLab.sharpness(TextureLab.Frame("c", fill(0.5, 10, 10))))
    k = TextureLab.Frame("k", Float64[isodd(i + j) ? 0.0 : 1.0 for i in 1:10, j in 1:10])
    @test maximum(TextureLab.sharpness(k)) > 0
end

@testset "sharpness is higher on the sharp half than the flat half" begin
    s = TextureLab.sharpness(TextureLab.Frame("s", stepfield()))
    @test mean(s[:, 1:8]) > mean(s[:, 13:20])
end

@testset "seam_mask flags the sharp/flat boundary and nothing else" begin
    s = TextureLab.sharpness(TextureLab.Frame("s", stepfield()))
    mask = TextureLab.seam_mask(s; threshold = 0.5 * maximum(s))
    @test any(mask[:, 9:12])     # the boundary column band
    @test !any(mask[:, 1:3])     # deep in the sharp half
    @test !any(mask[:, 18:20])   # deep in the flat half
end

@testset "regions returns one bounding box per connected component" begin
    mask = falses(5, 5)
    mask[2:3, 2:4] .= true
    rs = TextureLab.regions(mask; kind = :seam)
    @test length(rs) == 1
    @test rs[1].rows == 2:3
    @test rs[1].cols == 2:4
    @test rs[1].kind == :seam
end

@testset "seam_mask does not flag the image border" begin
    k = Float64[isodd(i + j) ? 0.0 : 1.0 for i in 1:12, j in 1:12]
    s = TextureLab.sharpness(TextureLab.Frame("k", k))
    mask = TextureLab.seam_mask(s; threshold = 0.05)
    @test !any(mask[1, :]) && !any(mask[end, :])
    @test !any(mask[:, 1]) && !any(mask[:, end])
end

