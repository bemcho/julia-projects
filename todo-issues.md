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
