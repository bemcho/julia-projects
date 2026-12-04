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
- **Fix:** add a static mode to `VramLab/bin/vramlab.jl` that needs no measured TSV. Estimate
  resident geometry and texture bytes separately from referenced vertex/index buffers, image
  formats and mip levels, not compressed file size. Preserve measured mode and label values
  `measured`, `estimated` or `unknown`. A Zone far mesh shares its near material; count its
  textures only once across the pair.
- **Done when:** a known-size GLB with no TSV gets a breakdown, a shared texture counts once,
  and an unsupported format stays unknown. Compare a static estimate to a held-out measured
  asset and report the difference. Pair the breakdown with the LODLab result below by catalogue ID.

## LODLab has no swap distances for the Zone models

- **What:** LODLab knows no near/far swap distances for `assets/models/zone/` (the
  `assets/zone.rs` catalogue in roadside-picnic-overwatch), so it reports every Zone tier as
  "not drawn".
- **Found:** 2026-12-01, during the same catalogue work.
- **Fix:** export effective swap distances and scale from the game's drawing code alongside
  the Zone catalogue; consume them in `LODLab/src/distances.jl`. Report each medium/low
  mesh's triangles and projected density at its actual swap distance.
- **Done when:** a real Zone prop has both its tier report and the VramLab breakdown above,
  so the artist can see whether to simplify geometry or textures before a playtest.
  A missing distance reads `unknown`, not "not drawn". This feeds the game's existing
  **Build missing Blender ambient models and tiers** item; it does not certify grounding.

## ColliderLab has no "reachable roofed interior" query

- **What:** finding the most-roofed walkable cell inside a building that can be reached on foot
  from outside (where a cobweb anomaly hides) needed a one-off scratch script over the
  colliders dump (`target/world-dump/colliders.csv` of roadside-picnic-overwatch).
- **Found:** 2026-12-01, while choosing the three cobweb rows of the anomaly scatter
  (branch `zone-placement-rows`; rows in `src/zone/scatter/rows.rs`).
- **Fix:** combine a complete posed-pillar sweep with matching terrain, body dimensions and
  site entrance. Flood walkable ground from outside through the entrance, testing floor
  support and headroom separately from overhead cover. Rank only reachable cells and return
  coordinates, headroom and an entrance-to-cell path. Reject partial sweeps; mark unsupported
  stacked floors rather than flattening them.
- **Done when:** an accessible roofed room ranks, a better-covered sealed room and a doorway
  too narrow for the body do not. Walk one reported path at a cobweb site in-game and verify
  there is a rendered roof: pillars alone prove collider cover, not a visible ceiling.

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
- **Fix:** add an ignored game dump alongside the click-order test that records its starts,
  mover, target, route segments and nearest approach to the pool with the grinder active and
  spent. Compare outcomes for the same starts in MazeLab, not exact polylines. Map the first
  disputed segment, coordinates and blocking reason; use it to decide between local
  refinement on the actual cut surface and game-exported traversal edges.
- **Done when:** both planners agree the active grinder bars the tested walk and the spent
  grinder permits the ramp route. Restore `sphere_sealed` in `MazeLab/test/test_real.jl`
  only after both controls pass. Do not edit the layout to make the lab agree; this checks
  click orders, not cliff scrambling.
