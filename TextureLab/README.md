# TextureLab

Read rendered PNG frames of the *Roadside Picnic* Bevy world and report
texture-quality defects a human would otherwise hunt for by eye: **sharpness
seams** (a resolution step or a misaligned texture edge) and **soft patches**
(regions anomalously blurrier than their surroundings).

It is pure analysis over PNG files: it captures nothing, and the game never
reads anything it writes.

## Requirements

- Julia **1.13.4** (`~/.local/bin/julia`).
- `CairoMakie` for annotated plots (first run precompiles, ~1 GB / a few minutes).

## Install

```bash
cd ~/Projects/Hobby/JuliaWorld
julia --project=TextureLab -e 'using Pkg; Pkg.instantiate()'
```

## Capture frames (outside the tool)

Capture the world however you already do — the X11 screenshot helper
(`media/x11-app-screenshot/capture.sh`, referenced by the game's verification
docs) or any PNGs — along a camera path that covers the world. Put them in one
directory. The tool does not capture.

## Analyse

```bash
julia --project=TextureLab TextureLab/bin/texture-lab.jl \
    --frames DIR --out /tmp/texture-lab
```

Outputs, outside the game repo:

- `report.md` — the counts and a ranked list of findings;
- `metrics.json` — the counts, for diffing two runs;
- `plots/<frame>/sharpness.png` and `plots/<frame>/annotated.png` per frame.

## Thresholds

Two knobs, both config-driven (never hardcoded in Julia):

- `seam_threshold` — how sharp a drop in the sharpness map must be to count as
  a seam (default `0.05`);
- `soft_threshold` — how far below the local median a region must fall to count
  as a soft patch (default `0.02`).

Pass a config file with `--config FILE`, or drop a `config.json` beside the
frames. The tool always exits 0 — it reports, it does not pass or fail.

## Tests

```bash
cd ~/Projects/Hobby/JuliaWorld
julia --project=TextureLab TextureLab/test/runtests.jl
```

Tests use synthetic images (checkerboard/step/patch fields), so they never need
the game checkout.
