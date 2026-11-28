"""
Sharpness over a frame, and the seam/region extraction built on it.

`sharpness` is the magnitude of the discrete Laplacian (a per-pixel detail
score): 0 on flat ground, high on edges and texture. `seam_mask` flags where
that score changes abruptly — a resolution step or a misaligned edge. `regions`
turns any bit mask into bounding boxes.
"""

import ImageFiltering
import Statistics: var

"""A flagged rectangle: `rows`/`cols` are 1-based bounds, `kind` is `:seam` or `:soft`."""
struct Region
    rows::UnitRange{Int}
    cols::UnitRange{Int}
    score::Float64
    kind::Symbol
end

"""
    sharpness(frame) -> Matrix{Float64}

Local variance of the discrete Laplacian over a ~7 px window — the spec's
metric: high on detail and texture, 0 on flat ground, and (unlike the raw
|Laplacian|) never a zero-valley at a blurred edge, so a defocused edge is not
"locally softer" than its neighbourhood. Mirrors at the border so a frame's
edge does not invent a sharpness step.
"""
function sharpness(frame::Frame)
    g = frame.gray
    rows, cols = size(g)
    lap = zeros(Float64, rows, cols)
    for j in 1:cols, i in 1:rows
        c = g[i, j]
        # Mirror at the border so a frame's edge does not invent a sharpness step.
        u = rows == 1 ? c : (i == 1 ? g[2, j] : (i == rows ? g[rows-1, j] : g[i-1, j]))
        d = rows == 1 ? c : (i == rows ? g[rows-1, j] : (i == 1 ? g[2, j] : g[i+1, j]))
        l = cols == 1 ? c : (j == 1 ? g[i, 2] : (j == cols ? g[i, cols-1] : g[i, j-1]))
        r = cols == 1 ? c : (j == cols ? g[i, cols-1] : (j == 1 ? g[i, 2] : g[i, j+1]))
        lap[i, j] = u + d + l + r - 4c
    end
    return ImageFiltering.mapwindow(var, lap, (3, 3))
end

"""`true` where the gradient magnitude of `sharp` exceeds `threshold`."""
function seam_mask(sharp::Matrix{Float64}; threshold::Float64)
    rows, cols = size(sharp)
    mask = falses(rows, cols)
    for j in 1:cols, i in 1:rows
        g = 0.0
        i < rows && (g += (sharp[i+1, j] - sharp[i, j])^2)
        j < cols && (g += (sharp[i, j+1] - sharp[i, j])^2)
        mask[i, j] = sqrt(g) > threshold
    end
    _clear_border!(mask)
    return mask
end

# The variance window's padding makes the outer ~3 px unreliable, and a frame's
# edge is never a texture defect, so neither detector flags it.
function _clear_border!(mask::BitMatrix)
    rows, cols = size(mask)
    m = min(3, rows, cols)
    mask[1:m, :] .= false; mask[end-m+1:end, :] .= false
    mask[:, 1:m] .= false; mask[:, end-m+1:end] .= false
    return mask
end

"""One `Region` per 4-connected component of `mask`; `score` is the max `sharp` inside (0 when absent)."""
function regions(mask::BitMatrix; kind::Symbol,
                 sharp::Union{Nothing,Matrix{Float64}} = nothing)
    rows, cols = size(mask)
    visited = falses(rows, cols)
    out = Region[]
    for j in 1:cols, i in 1:rows
        (mask[i, j] && !visited[i, j]) || continue
        visited[i, j] = true
        stack = [(i, j)]
        rmin = rmax = i
        cmin = cmax = j
        while !isempty(stack)
            ci, cj = pop!(stack)
            rmin = min(rmin, ci); rmax = max(rmax, ci)
            cmin = min(cmin, cj); cmax = max(cmax, cj)
            for (di, dj) in ((-1, 0), (1, 0), (0, -1), (0, 1))
                ni, nj = ci + di, cj + dj
                if 1 <= ni <= rows && 1 <= nj <= cols && mask[ni, nj] && !visited[ni, nj]
                    visited[ni, nj] = true
                    push!(stack, (ni, nj))
                end
            end
        end
        bounds = (rmin:rmax, cmin:cmax)
        score = sharp === nothing ? 0.0 : maximum(sharp[bounds[1], bounds[2]])
        push!(out, Region(bounds[1], bounds[2], score, kind))
    end
    return out
end
