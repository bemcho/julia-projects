"""
Frame loading and config. The boundary artifact is a directory of PNGs; the
tool ships no capture code and the game never reads what it writes.
"""

import FileIO
import ImageIO          # PNG support for FileIO.load/save
import ImageCore: Gray  # grayscale pixel type

using ImageFiltering  # not used here yet; declared for later tasks

"""One rendered frame: a filename and its grayscale content in `0..1`."""
struct Frame
    name::String
    gray::Matrix{Float64}
end

"""
    load_frame(path) -> Frame

Read a PNG into a `Frame` whose `gray` is a `Float64` matrix in `0..1`.
"""
function load_frame(path::AbstractString)
    img = FileIO.load(path)
    gray = Float64.(Gray.(img))
    return Frame(basename(path), gray)
end

"""All `*.png` under `dir`, sorted by filename, each at its own resolution."""
function load_frames(dir::AbstractString)
    names = sort(filter(f -> endswith(lowercase(f), ".png"), readdir(dir)))
    return [load_frame(joinpath(dir, n)) for n in names]
end

# A flat object of numbers, like TerrainLab's meta.json; a key scan keeps the
# tool stdlib-only for the one config file it reads.
function _config_number(text::AbstractString, key::AbstractString)
    m = match(Regex("\"" * key * "\"\\s*:\\s*(-?[0-9][0-9eE+.\\-]*)"), text)
    m === nothing && return nothing
    return parse(Float64, m.captures[1])
end

"""
    load_config(path) -> Dict

Thresholds `seam_threshold` and `soft_threshold`. Values come from the file
when present and from the defaults below otherwise; nothing here is a world
constant, and callers may pass their own config instead.
"""
function load_config(path::AbstractString)
    defaults = Dict{String,Any}("seam_threshold" => 0.05, "soft_threshold" => 0.02)
    isfile(path) || return defaults
    text = read(path, String)
    for key in ("seam_threshold", "soft_threshold")
        v = _config_number(text, key)
        v === nothing || (defaults[key] = v)
    end
    return defaults
end
