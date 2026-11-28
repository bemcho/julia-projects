#!/usr/bin/env julia
#
# Texture Lab CLI: read rendered PNG frames and report texture-quality defects.
#
#   julia --project=TextureLab TextureLab/bin/texture-lab.jl \
#       --frames DIR --out DIR [--config FILE]

using TextureLab

const USAGE = """
usage: texture-lab.jl --frames DIR --out DIR [--config FILE]

  --frames  directory of rendered PNG frames
  --out     directory for report.md, metrics.json and plots/
  --config  JSON numbers overriding seam_threshold, soft_threshold
            (default: DIR/config.json if present)
"""

function parse_args(argv)
    opts = Dict{String,String}()
    i = 1
    while i <= length(argv)
        arg = argv[i]
        if arg in ("--frames", "--out", "--config")
            i == length(argv) && error("$arg needs a value")
            opts[arg[3:end]] = argv[i + 1]
            i += 1
        else
            error("unknown argument: $arg")
        end
        i += 1
    end
    return opts
end

function write_metrics(path::AbstractString, results::Dict{String,Any})
    open(path, "w") do io
        println(io, "{")
        println(io, "  \"frames\": ", results["frames"], ",")
        println(io, "  \"seams\": ", results["seams"], ",")
        println(io, "  \"soft_patches\": ", results["soft_patches"])
        println(io, "}")
    end
    return nothing
end

function main(argv)
    opts = try
        parse_args(argv)
    catch err
        println(stderr, err)
        println(stderr, USAGE)
        return 2
    end

    frames_dir = get(opts, "frames", nothing)
    out = get(opts, "out", nothing)
    if frames_dir === nothing || out === nothing
        println(stderr, USAGE)
        return 2
    end

    frames = load_frames(frames_dir)
    config = load_config(get(opts, "config", joinpath(frames_dir, "config.json")))
    results = analyse(frames; config = config)

    mkpath(out)
    open(joinpath(out, "report.md"), "w") do io
        render_report(results, io)
    end
    write_metrics(joinpath(out, "metrics.json"), results)

    plots_dir = joinpath(out, "plots")
    mkpath(plots_dir)
    for frame in frames
        found = [f for f in results["findings"] if f.frame == frame.name]
        for path in write_plots(frame, found, plots_dir)
            println("plot = ", path)
        end
    end

    println("frames = ", results["frames"])
    println("seams = ", results["seams"])
    println("soft_patches = ", results["soft_patches"])
    return 0
end

exit(main(ARGS))
