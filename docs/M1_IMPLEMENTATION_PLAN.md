# M1 Implementation Plan — Echo Lab

## Objective

Deliver a parser-clean, testable, playable offline laboratory that proves one interaction: every eight seconds, one immutable recording of the live player becomes a looping echo that repeats movement and Ink Strikes. Keep all work inside the M1 acceptance criteria.

## Guardrails

- Use Godot 4.7 stable and typed GDScript only.
- Keep physics at 60 Hz and recording at 30 samples per second.
- Use only procedural, built-in presentation.
- Centralize tuning values and keep systems focused.
- Add no M2 or later systems.
- Do not report M1 as complete without parser/import validation, automated test results, and honest separation of manual observations from unverified behavior.

## Ordered implementation

### A. Environment inspection, Git setup, and documentation

- Inspect the workspace before editing.
- Detect Git and whether the directory is already a repository.
- Detect the exact Godot 4.7 stable executable command/path.
- Initialize Git only if needed; commit only when identity is already configured.
- Add a Godot `.gitignore`, project constitution, vision, technical design, milestone roadmap, decision log, and this plan.
- Do not add a license or download software/assets.

**Gate:** The repository constraints and exact available validation path are known before gameplay work begins.

### B. Godot project settings and main arena

- Create `project.godot` with the required main scene, input mappings, 1280 × 720 window behavior, and 60 Hz physics.
- Create a single-screen off-white arena with dark, visible boundaries.
- Establish authored start markers for one player and at least three dummies.
- Add the minimal HUD scaffold without maintaining an independent countdown.

**Gate:** The project imports and the main scene loads without parser errors.

### C. Player movement and Ink Strike

- Implement normalized eight-direction movement at the centralized speed.
- Clamp or resolve motion inside the arena.
- Preserve last non-zero facing and draw a clear facing indicator.
- Add one cooldown-limited forward Ink Strike with readable lunge and procedural feedback.

**Gate:** Movement is responsive, diagonals are normalized, bounds hold, and strike timing cannot be spammed.

### D. Combat hitbox/hurtbox behavior and training dummies

- Separate attack areas from hurtboxes.
- Exclude the source hurtbox and deduplicate targets for each activation.
- Add controlled dummy knockback, impact flash, and arena containment.
- Add live-player knockback, temporary control loss, impact feedback, and post-hit protection in preparation for echo attacks.

**Gate:** Player strikes affect each dummy at most once per activation; no health/death system is introduced.

### E. Pure recording data model

- Define typed movement samples and discrete action events.
- Define completed recording evaluation and interpolation without scene dependencies.
- Make finalized data semantically immutable and keep storage bounded.
- Establish an explicit segment endpoint convention.

**Gate:** Pure tests prove monotonic timestamps, bounded eight-second sample count, completed-recording immutability, interpolation, and once-per-interval action consumption.

### F. Segment timer and recorder

- Record realized live-player transforms at absolute 30 Hz sample times, independent of rendering.
- Capture Ink Strike activation time and facing as discrete events.
- Use an authoritative eight-second segment schedule that carries overshoot and cannot drift.
- Finalize and replace the open recording at a boundary without losing a visible frame.

**Gate:** The HUD and recorder can observe the same stable countdown, and consecutive segments do not mutate one another.

### G. Echo playback

- Create a non-solid, translucent echo with a generation label and independent clock.
- Interpolate movement from a completed recording.
- Trigger each recorded strike once at the crossed time, with recorded facing.
- Loop the recording cleanly without reading live input or writing recording data.
- Route echo attacks to dummies and the live-player hurtbox.

**Gate:** A first echo appears at eight seconds, replays the route/strike timing, loops, does not body-block, and can visibly knock back the player.

### H. Three-echo lifecycle

- Spawn one generation for every completed segment.
- Track active generations in insertion order.
- Remove the oldest cleanly when a fourth is added.
- Ensure cleanup removes attack areas, timers, and associated bookkeeping.

**Gate:** The fourth addition leaves exactly three active echoes and no orphaned collision or signal behavior.

### I. HUD and debug visualization

- Display the authoritative `NEXT ECHO` countdown, active count, controls, and title.
- Toggle a legible F1 overlay containing current path/samples, segment index, sample count, per-echo progress, attack state, and live-player state.
- Keep all debug drawing observational and inexpensive.
- Add a restrained `INK!` spawn announcement.

**Gate:** Debug on/off does not change gameplay timing or results.

### J. Reset behavior

- Make `R` remove echoes, clear recordings/bookkeeping, reset the timer and counters, restore actor transforms, clear combat/transient states, and reset HUD values.
- Confirm repeated resets do not duplicate nodes or signals.

**Gate:** Reset works before and after echo creation and can be repeated without errors or stale state.

### K. Automated tests

- Implement a dependency-free headless runner with clear per-test PASS/FAIL output and non-zero failure exit.
- Cover all eight required recording, playback, lifecycle, reset, and resource-load checks.
- Keep algorithmic tests deterministic and isolate scene-load checks from manual feel judgments.

**Gate:** All automated tests pass in the detected Godot 4.7 stable executable.

### L. Runtime validation and cleanup

- Run engine import/parser validation.
- Launch the main scene and inspect Output for errors/warnings caused by project code.
- When interactive control/display is available, observe echo creation at 8, 16, 24, and 32 seconds; oldest replacement; recorded strikes; player knockback; body non-blocking; and repeated reset.
- Fix project-code warnings and crashes without deleting working scope.

**Gate:** Automated results and manual observations are recorded separately; unavailable manual checks remain explicitly unverified.

### M. Documentation update and final report

- Update commands, constants, architecture, behavior, and known limitations to match the verified implementation.
- Capture file changes and `git diff --stat` when available.
- Report status, environment, implementation, validation commands/exit codes, controls, known issues, run instructions, and the smallest next task.
- Do not recommend or implement M2 until M1 acceptance is complete and reviewed.

**Gate:** The handoff is reproducible and makes no unsupported PASS claim.

## M1 completion checklist

- [x] Godot project imports and opens without parser errors.
- [x] Main scene launches.
- [x] Player movement is normalized, responsive, and arena-bounded in engine integration.
- [x] Ink Strike is cooldown-limited and hits dummies once per activation; visible feel remains a human check.
- [x] Dummies receive stable impact and bounded knockback in engine integration.
- [x] A completed echo recording is created every eight seconds without drift.
- [x] Echo movement and strikes replay at recorded timing in the deterministic smoke.
- [x] Echo attacks can knock back the live player with post-hit protection.
- [x] Echo bodies do not block movement.
- [x] Only three echoes remain; the fourth replaces the oldest.
- [ ] F1 diagnostics are useful and observational.
- [x] Repeated `R` resets restore the complete lab cleanly in integration and full smoke.
- [x] Required model, integration, and smoke tests pass headlessly.
- [ ] Interactive checks are completed or explicitly marked unverified.
- [x] README run/test commands match the validated Godot 4.7 command surface.
- [x] No external dependency, asset, license, or post-M1 feature was added.

## Implementation handoff — 2026-07-09

The M1 project structure and gameplay code have been implemented through step M. A dependency-free runner declares all required automated checks, and a separate repository-level static audit passed 46 of 46 checks covering file presence, settings, inputs, resource references, scene headers, constants, test declarations, UTF-8 validity, and the absence of external assets.

At the original implementation handoff, Godot 4.7 stable was not installed or discoverable, so the parser/import gate, headless test results, runtime launch, visual behavior, input feel, echo cadence observations, collision outcomes, and repeated-reset playtest were unverified. The checklist therefore remained unchecked at that time, and the handoff was correctly reported as PARTIAL rather than as milestone completion.

## Engine validation handoff — 2026-07-09

The official portable Godot `4.7.stable.official.5b4e0cb0f` build now imports the project cleanly. Model tests pass `11/11`, scene/physics integration passes `7/7`, and the asserted 2,100-tick smoke passes `6/6`, including exact 8/16/24/32-second boundaries, recorded combat replay, three-echo replacement, arena bounds, and repeated reset. See [`M1_VALIDATION.md`](M1_VALIDATION.md) for reproducible evidence.

The remaining unchecked items are intentionally human-facing: F1 usefulness and the recorded interactive playtest session. No later milestone work is authorized by this validation result.
