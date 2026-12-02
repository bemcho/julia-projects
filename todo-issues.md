# Tooling issues (work queue)

Defects in the tools in this umbrella (and in the Julia tooling around them),
found while using them. Agents read this before using or changing a tool here,
fix entries when cheap or when the task touches them (deleting the entry in the
same commit as the fix), and report new and open entries to the human. Each
entry: what is wrong, how it shows, where, when it was found, and a suggested
fix.

## VramLab cannot cost a model without measured playtest data

- **What:** VramLab refuses to estimate the VRAM of a GLB that has no measured row from a playtest
  trace, so a new asset cannot be costed before it is in the game.
- **How it shows:** costing the new Zone props (`assets/models/zone/{medium,low}/` in
  roadside-picnic-overwatch) gave no answer; the agent re-implemented VramLab's costing rule in a
  scratch script instead.
- **Found:** 2026-12-01, while building the Zone model catalogue (branch `zone-asset-catalogue`).
- **Fix:** add a static mode that costs a GLB from its own buffers and textures (the rule already
  in VramLab), used when no measured row exists, and say which mode produced the number.

## LODLab has no swap distances for the Zone models

- **What:** LODLab knows no near/far swap distances for `assets/models/zone/` (the
  `assets/zone.rs` catalogue in roadside-picnic-overwatch), so it reports every Zone tier as
  "not drawn".
- **Found:** 2026-12-01, during the same catalogue work.
- **Fix:** read the Zone tiers' swap distances (add them to the game's world dump or to LODLab's
  table) so the tiers are scored like the plant and tree tiers.

## ColliderLab has no "reachable roofed interior" query

- **What:** finding the most-roofed walkable cell inside a building that can be reached on foot
  from outside (where a cobweb anomaly hides) needed a one-off scratch script over the
  colliders dump (`target/world-dump/colliders.csv` of roadside-picnic-overwatch).
- **Found:** 2026-12-01, while choosing the three cobweb rows of the anomaly scatter
  (branch `zone-placement-rows`; rows in `src/zone/scatter/rows.rs`).
- **Fix:** add a ColliderLab query: per site, walkable cells ranked by roof cover, filtered to
  those connected to open ground, so the cobweb spots can be rechecked when a site's scan changes.

## MazeLab's 2 m grid reads the crater seal as open

- **What:** with the ramp grinder (anomaly 39) on watch, MazeLab still reaches the Golden Sphere:
  it reads a 6-8 m strip between the grinder and the seal's bald (40), at about (-1240, 88), as
  walkable ground under 45 degrees. The game's own `the_sphere_is_reached_only_past_the_ramp_grinder`
  (player/orders.rs, green) says every walk passes within the grinder's 4.8 m.
- **How it shows:** `sphere_sealed` is false in every MazeLab report (a findings line says so);
  the real-dump test no longer asserts it.
- **Where:** `MazeLab/src/raster.jl` (`_rasterize_ground!`: grade by central difference on the
  2 m height grid; pillars dropped against `mesh_height_at`, not the ramp's cut).
- **Found:** 2026-12-02, building MazeLab (Zone-as-a-maze phase 1, branch `maze-lab`).
- **Fix:** rasterize the crater at 1 m, or take the grade from the game's own planner rule
  (`orders.rs`' crater solids at the height each leg is walked on), then assert `sphere_sealed`
  again in `test/test_real.jl`.
