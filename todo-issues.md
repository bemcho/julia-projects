# Tooling issues (work queue)

Defects found in these tools while using them. Agents read this before using or
changing a tool here, fix entries when cheap or when the task touches them
(deleting the entry in the same commit as the fix), and report new and open
entries to the human. Each entry: what is wrong, how it shows, where, when it
was found, and a suggested fix.

## TerrainLab: plots are transposed

- **What:** `TerrainLab/src/plots.jl:48` passes the loaded grid straight to
  `CairoMakie.heatmap!`. `load.jl:91` builds planes as `[z, x]` (row = z), and
  Makie draws the first index along the horizontal axis, so the plots show z
  across and x up.
- **How it shows:** `slope.png`, `drainage.png`, `reach.png` and `sight.png` are
  not a top view; the map looks rotated and mirrored compared with
  `doc/Roadside_map.jpg` and the in-game map.
- **Found:** 2026-11-29, running TerrainLab on the roadside-picnic terrain (dump
  of 1721×1721 cells at 2 m, `--start 807,1281`).
- **Fix:** plot `permutedims(grid)` (or swap the axes), and label the axes with
  world X/Z in metres from `meta.json` (`origin_x`, `origin_z`, `spacing`).
  Check which way is north against the game map. Add a test that a grid hot
  only at its first row lands along the bottom/top edge, not the left edge.

## TraceLab: the frames CSV's sixth column (`landed`) is ignored

- **What:** since 2026-11-29 the game's `--trace-frames` CSV
  (`src/frame_trace.rs`) has a sixth column, `landed`: the scans first on the
  GPU in that frame (`;`-joined). The time gap before a `landed` row is the
  frame that uploaded those scans, and that is what a hitch hunt needs.
  `admitted` only marks when a scan starts loading, seconds earlier.
  `TraceLab/src/load_frames.jl` reads five columns and drops the sixth.
- **How it shows:** TraceLab can't attribute a frame-time spike to the scan
  upload that caused it.
- **Found:** 2026-11-29, adding `--trace-frames` to the game (hangar stutter:
  each landing measured as a 115-200 ms gap at P0, 1.1-2.4 s at P3/P5).
- **Fix:** add `landed::Vector{String}` to `FrameRow` (an empty vector when
  the column is missing), and report each landing with the frame-time gap
  before it, plus the P-state there when `--gpu` is given.
