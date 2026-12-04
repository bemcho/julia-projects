# julia-projects

Julia tooling for the *Roadside Picnic* Bevy game. Each tool is its own
repository, kept here as a git submodule, with its own `Project.toml` and test
suite. Nothing here is read by the game at runtime.

Clone everything:

```bash
git clone --recurse-submodules git@github.com:bemcho/julia-projects.git
```

…or just one tool:

```bash
git clone git@github.com:bemcho/terrain-lab.git
git clone git@github.com:bemcho/texture-lab.git
git clone git@github.com:bemcho/trace-lab.git
git clone git@github.com:bemcho/vram-lab.git
git clone git@github.com:bemcho/spot-lab.git
git clone git@github.com:bemcho/prefill-lab.git
git clone git@github.com:bemcho/route-lab.git
git clone git@github.com:bemcho/collider-lab.git
git clone git@github.com:bemcho/rock-lab.git
git clone git@github.com:bemcho/hitch-lab.git
git clone git@github.com:bemcho/ramp-lab.git
git clone git@github.com:bemcho/broadphase-lab.git
git clone git@github.com:bemcho/upload-lab.git
git clone git@github.com:bemcho/lod-lab.git
git clone git@github.com:bemcho/dressing-lab.git
git clone git@github.com:bemcho/maze-lab.git
```

| Tool | Repo | What it does |
|---|---|---|
| `TerrainLab/` | [terrain-lab](https://github.com/bemcho/terrain-lab) | Reads a dumped terrain field and reports slope, drainage, reachability and sightlines with PNG plots. |
| `TextureLab/` | [texture-lab](https://github.com/bemcho/texture-lab) | Detects texture-quality defects (sharpness seams, soft patches) in rendered game frames. |
| `TraceLab/` | [trace-lab](https://github.com/bemcho/trace-lab) | Reads Bevy `trace_chrome` traces and the game's `--trace-frames` CSV: frame times per run and window, span costs, P-state split, changepoints, scan landings. |
| `VramLab/` | [vram-lab](https://github.com/bemcho/vram-lab) | Fits GPU VRAM per file byte by asset class from the scans' GLBs, and ledgers what each `--vram` tier holds. |
| `SpotLab/` | [spot-lab](https://github.com/bemcho/spot-lab) | Searches a relief for the flattest spot a human picked by eye, and reports whether it beats them. |
| `PrefillLab/` | [prefill-lab](https://github.com/bemcho/prefill-lab) | Searches the UHD prefill permutation against the game's distance-squared order with GRASP and Tabu. |
| `RouteLab/` | [route-lab](https://github.com/bemcho/route-lab) | Measures route turn radii and swept-body excursion, and optimises waypoints with Harmony Search. |
| `ColliderLab/` | [collider-lab](https://github.com/bemcho/collider-lab) | Audits whether a model's collider pillars seal it against a body, and reports the widest gap a body walks through. |
| `RockLab/` | [rock-lab](https://github.com/bemcho/rock-lab) | Measures rock placement against its own density targets and searches a better one with Extremal Optimization and SA. |
| `HitchLab/` | [hitch-lab](https://github.com/bemcho/hitch-lab) | Flags unfamiliar frame-time hitches with negative selection, after learning what a normal run looks like. |
| `RampLab/` | [ramp-lab](https://github.com/bemcho/ramp-lab) | Maps the Pareto front of haul-road centrelines (length, cut, fill, grade, turn) the scalarised planner hides. |
| `BroadphaseLab/` | [broadphase-lab](https://github.com/bemcho/broadphase-lab) | Counts the collider transforms and tests a spatial index would save, on the real 139k-pillar dump. |
| `UploadLab/` | [upload-lab](https://github.com/bemcho/upload-lab) | Splits the frame-time tail into scan uploads and models spreading an upload over k frames. |
| `LODLab/` | [lod-lab](https://github.com/bemcho/lod-lab) | Measures what each LOD tier delivers in triangles per projected pixel at its own swap distance. |
| `DressingLab/` | [dressing-lab](https://github.com/bemcho/dressing-lab) | Places the Zone's ambient dressing so every anomaly's tell is in sight before a route reaches it (coverage, then view, then density) and writes the rows the game bakes. |
| `MazeLab/` | [maze-lab](https://github.com/bemcho/maze-lab) | Measures whether the Zone is a maze with several ways through (distinct ways by the keep-apart rule, chokes, min-cut, story legs against their own line, open fields, dead ends, sealed pockets) and proposes appended anomaly rows and prop walls that trip the obvious lines. |

Design and plans live in `~/Projects/agentic/superpowers-docs/julia-projects/` (specs and plans), not in this repo.

## Conventions

- [`todo-new.md`](todo-new.md) ranks proposed tooling work and links to existing issues where applicable.
- [`todo-issues.md`](todo-issues.md) is the work queue of known defects in these tools: record any you
  find, read it before using or changing a tool, and delete an entry in the commit that fixes it.
- Run a tool's tests from the umbrella root: `julia --project=<Tool> <Tool>/test/runtests.jl`.
- Tools never write into the game checkout; data crosses the boundary as files the game's own
  code produces.
- No runtime threshold lives only in Julia: numbers come from the dump's `meta.json`, the
  frames' config, or an explicit config file.
