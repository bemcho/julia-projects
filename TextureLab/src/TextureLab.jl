"""
    TextureLab

Read rendered PNG frames of the Bevy world and report texture-quality defects —
sharpness seams (resolution mismatch / misalignment edges) and anomalously soft
patches — with annotated plots.

The tool is pure analysis over PNG files: it captures nothing and the game
never reads anything it writes.
"""
module TextureLab

export Frame, load_frame, load_frames, load_config,
       sharpness, seam_mask, Region, regions,
       soft_mask, analyse, render_report, write_plots

include("load.jl")
include("sharpness.jl")
include("report.jl")
include("plots.jl")

end # module
