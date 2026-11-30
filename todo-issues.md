# Tooling issues (work queue)

Defects found in these tools while using them. Agents read this before using or
changing a tool here, fix entries when cheap or when the task touches them
(deleting the entry in the same commit as the fix), and report new and open
entries to the human. Each entry: what is wrong, how it shows, where, when it
was found, and a suggested fix.

## TerrainLab loads CairoMakie eagerly, costing 4.4 s on every `using`

- **What:** `src/TerrainLab.jl` includes `plots.jl` unconditionally and `plots.jl`
  does `import CairoMakie`. So every `using TerrainLab` — including a run with no
  `--plots` — pays the full CairoMakie load.
- **How it shows:** measured on this machine, `julia --startup-file=no -e 'using
  TerrainLab'` takes **4.43 s**; the equivalent for TraceLab is **0.25 s**. The CLI
  pays it before any work, so every `terrain-lab.jl` run is a second slower than it
  needs to be, and the docs have to warn about it.
- **Where:** `TerrainLab/src/TerrainLab.jl` (the `include("plots.jl")`),
  `TerrainLab/src/plots.jl` (`import CairoMakie` at module scope).
- **Suggested fix:** copy TraceLab's working pattern — keep `plots.jl` out of the
  module's `include`, add `ensure_plots()`, and reach the plot methods through
  `Base.invokelatest` (a lazy `import` inside a function does not work; that is the
  world-age trap). TraceLab measured 3.9 s -> 0.25 s with it. Do the same for
  `gunlab.jl`'s plotting if it pulls the same dependency. The skill
  `julia-tools/references/terrain.md` documents the current cost and will need the
  number updated when this lands.
- **Found:** 2026-11-29, while auditing the skills for staleness; the skill was
  documenting "import eagerly" as advice, which this contradicts.
