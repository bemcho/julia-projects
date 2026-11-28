"""
Annotated plots for a frame: a sharpness heatmap and the same heatmap with the
frame's findings outlined. CairoMakie (CPU), no GPU.
"""

import CairoMakie

"""`sharpness.png` and `annotated.png` in a per-frame subdirectory; `findings` is any iterable with `rows`/`cols`."""
function write_plots(frame::Frame, findings, out_dir::AbstractString)
    dir = joinpath(out_dir, splitext(frame.name)[1])
    mkpath(dir)
    s = sharpness(frame)

    fig = CairoMakie.Figure()
    ax = CairoMakie.Axis(fig[1, 1]; title = "sharpness", aspect = CairoMakie.DataAspect())
    hm = CairoMakie.heatmap!(ax, s; colormap = :viridis)
    CairoMakie.Colorbar(fig[1, 2], hm)
    sharp_path = joinpath(dir, "sharpness.png")
    CairoMakie.save(sharp_path, fig)

    fig2 = CairoMakie.Figure()
    ax2 = CairoMakie.Axis(fig2[1, 1]; title = "findings", aspect = CairoMakie.DataAspect())
    CairoMakie.heatmap!(ax2, s; colormap = :viridis)
    for r in findings
        x = Float64[r.cols.start, r.cols.stop, r.cols.stop, r.cols.start, r.cols.start]
        y = Float64[r.rows.start, r.rows.start, r.rows.stop, r.rows.stop, r.rows.start]
        CairoMakie.lines!(ax2, x, y; color = :red)
    end
    annotated_path = joinpath(dir, "annotated.png")
    CairoMakie.save(annotated_path, fig2)

    return [sharp_path, annotated_path]
end
