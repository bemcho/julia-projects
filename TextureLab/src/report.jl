"""
Soft-patch detection and the whole-frame report.

A soft patch is a region whose sharpness falls below its local neighbourhood
median — i.e. *locally* anomalous softness, not an absolute "too blurry" grade
(which RGB alone cannot judge against fog and depth-of-field).
"""

import ImageFiltering
import Statistics: median

"""`true` where `sharp` is more than `threshold` below its local median (a ~9 px window)."""
function soft_mask(sharp::Matrix{Float64}; threshold::Float64)
    med = ImageFiltering.mapwindow(median, sharp, (9, 9))
    mask = sharp .< (med .- threshold)
    return _clear_border!(mask)
end

"""
    analyse(frames; config = Dict()) -> Dict

Measure every frame: count seams and soft patches and collect each as a finding
`(frame, rows, cols, score, kind)`, ranked by score. Thresholds come from
`config` (the CLI passes `load_config`), defaulting to the loader's defaults.
"""
function analyse(frames::Vector{Frame}; config::Dict{String,Any} = Dict{String,Any}())
    seam_threshold = Float64(get(config, "seam_threshold", 0.05))
    soft_threshold = Float64(get(config, "soft_threshold", 0.02))
    findings = Vector{Any}()
    nseams = 0
    nsoft = 0
    for frame in frames
        s = sharpness(frame)
        sm = seam_mask(s; threshold = seam_threshold)
        om = soft_mask(s; threshold = soft_threshold)
        om .&= .!sm          # a seam band is a discontinuity, not a soft patch
        for r in regions(sm; kind = :seam, sharp = s)
            nseams += 1
            push!(findings, (frame = frame.name, rows = r.rows, cols = r.cols,
                             score = r.score, kind = :seam))
        end
        for r in regions(om; kind = :soft, sharp = s)
            nsoft += 1
            push!(findings, (frame = frame.name, rows = r.rows, cols = r.cols,
                             score = r.score, kind = :soft))
        end
    end
    sort!(findings; by = f -> f.score, rev = true)
    return Dict{String,Any}(
        "frames" => length(frames),
        "seams" => nseams,
        "soft_patches" => nsoft,
        "findings" => findings,
    )
end

"""Write the measured counts and a ranked finding list as Markdown."""
function render_report(results::Dict{String,Any}, io::IO)
    println(io, "# Texture Lab report")
    println(io)
    println(io, "| metric | value |")
    println(io, "| --- | --- |")
    println(io, "| frames | ", results["frames"], " |")
    println(io, "| seams | ", results["seams"], " |")
    println(io, "| soft patches | ", results["soft_patches"], " |")
    println(io)
    println(io, "## findings")
    println(io)
    if isempty(results["findings"])
        println(io, "- none")
    else
        for f in results["findings"]
            println(io, "- ", f.kind, " in ", f.frame, ": rows ", f.rows,
                    ", cols ", f.cols, " (score ", round(f.score; digits = 4), ")")
        end
    end
    return nothing
end
