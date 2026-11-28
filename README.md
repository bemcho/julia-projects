# JuliaWorld

Julia tooling for the Roadside-Picnic Bevy game. One directory per tool; each has its own
`Project.toml` and test suite. Nothing here is read by the game at runtime.

| Tool | What it does |
|---|---|
| `TerrainLab/` | Reads a dumped terrain field and reports slope, drainage, reachability and sightlines with PNG plots. |

Design and plans live in `~/Projects/agentic/JuliaWorld/` (specs and plans), not in this repo.

## Conventions

- Run a tool's tests from the repo root: `julia --project=<Tool> <Tool>/test/runtests.jl`.
- Tools never write into the game checkout; data crosses the boundary as files the game's own
  code produces.
- No threshold lives only in Julia: numbers come from the dump's `meta.json` or an explicit config.
