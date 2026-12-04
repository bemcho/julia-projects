# Julia tooling backlog

The five Roadside Picnic items below are independent. Pick one; their order is
priority, not a dependency. Existing defects stay in `todo-issues.md`.

| Priority | Work item |
|---|---|
| 1 | [Check on-screen anomaly warnings](#dressinglab-check-on-screen-anomaly-warnings) |
| 2 | Preflight a new Zone asset: [estimate resident bytes](todo-issues.md#vramlab-cannot-cost-a-model-without-measured-playtest-data) and [score its rendered tiers](todo-issues.md#lodlab-has-no-swap-distances-for-the-zone-models) |
| 3 | [Compare MazeLab's crater routes with Bevy's click orders](todo-issues.md#mazelabs-2-m-grid-reads-the-crater-seal-as-open) |
| 4 | [Find reachable roofed cells for cobweb placement](todo-issues.md#colliderlab-has-no-reachable-roofed-interior-query) |
| 5 | [Find sound cues masked by ambience](#audiocuelab-find-sound-cues-masked-by-ambience) |

## DressingLab: check on-screen anomaly warnings

- **Question:** Which warning props does `DressingLab/src/visibility.jl` predict
  the player will see, but trees, buildings or fog hide until it is too late?
- **Build:** Export a checklist for one Chapter 4 leg from the ordered samples in
  `DressingLab/src/domain.jl`: walk, direction, station, hazard, acceptable
  tells and deadline. Capture normal, unhighlighted frames at those poses;
  record build, camera and weather. Join reviewer labels (`visible`,
  `not_visible`, `uncertain`) back to the checklist and report the first
  visible station, distance before the deadline, and frame link per hazard.
- **Done when:** Tests distinguish an early warning from a late one and never
  count missing or uncertain evidence as a pass. A designer can open the frame
  behind a reported result and decide whether to move the prop. The pilot feeds,
  but does not close, **Validate full-route occlusion and dressing performance**
  in the game's `todo-new.md`: that gate covers both chapters and every corridor,
  at least 0.90 observed coverage, same-device p99 within 5% of baseline, and VRAM
  within tier.

## AudioCueLab: find sound cues masked by ambience

- **Question:** Does the player hear the jelly fizz over wind, and does the
  armed grinder's deliberate hush in `src/audio/anomalies.rs` remain distinct?
  The game's distance-gain formula alone answers neither question.
- **Build:** Start with time-aligned cue-only, ambience-only and full-mix WAVs
  from the same scene at the same playback gain. Record build, listener pose,
  sample rate, cue window and whether sound or silence is intended. Report
  cue-to-background margin in the cue's frequency band and link the timestamped
  full-mix excerpt. For hush, compare ambience before and during the event.
- **Done when:** A louder background ranks the same cue as more masked; the
  hush fixture is not flagged as a missing sound. Missing or misaligned stems
  are unscorable. A reviewer can audition the clear and masked examples at
  matched playback gain. The score selects clips for listening, not automatic
  mix changes.
