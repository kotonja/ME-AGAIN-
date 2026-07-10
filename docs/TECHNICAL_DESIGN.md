# Technical Design — M1 Echo Lab

## Purpose

This document defines the M1 architecture and behavioral contracts. It describes the intended implementation boundary; later milestone systems are not part of this design.

## Technical baseline

- Engine: Godot 4.7 stable
- Language: typed GDScript only
- Presentation: 2D top-down, 1280 × 720 desktop window
- Simulation: fixed 60 Hz physics ticks
- Recording: 30 transform samples per second
- Segment duration: 8.0 seconds
- Active echo limit: 3 per live player
- Assets: procedural geometry, drawing methods, polygons, labels, and built-in nodes only

The project should favor text-based scenes and resources that can be inspected in Git. Gameplay values belong in one constants module rather than being duplicated across scripts.

## System boundaries

| Area | Responsibility | Must not do |
| --- | --- | --- |
| Main/lab coordinator | Own arena lifecycle, segment cadence, reset orchestration, and system wiring | Read raw input or contain recording/playback algorithms |
| Live player controller | Convert mapped input into bounded movement, facing, strike, and knockback state | Build or mutate completed recordings |
| Player presentation | Draw the player, facing, strike pulse, trail, and impact feedback | Decide combat outcomes |
| Combat | Activate attacks, deduplicate hits per activation, and deliver knockback/impact events | Physically block actors or own echo timing |
| Recorder | Sample realized live-player state and append discrete actions to the open segment | Read input as its primary replay source or play an echo |
| Recording data | Store timestamped transform samples and action events; evaluate interpolation | Refer to the live player or mutate after finalization |
| Echo actor | Advance its own clock, evaluate a completed recording, and replay strike events | Read current input, record itself, or spawn another echo |
| Echo manager | Spawn generations, enforce oldest-first three-echo limit, and clear bookkeeping | Control live-player movement |
| Training dummy | Receive stable kinematic knockback and show impact feedback | Use health, death, AI, or rigid-body simulation |
| HUD/debug view | Present authoritative timer and diagnostic snapshots | Maintain a second gameplay timer or alter simulation |

Focused nodes communicate through narrow methods and signals where that reduces coupling. No autoloaded global mutable state is required for M1.

## Authoritative update flow

Each physics tick follows a stable conceptual order:

1. The live controller resolves its current state, movement, facing, arena bounds, strike, and knockback.
2. Combat nodes update activation windows and report newly accepted hits.
3. The recorder takes any scheduled 30 Hz samples from the realized live transform and records new discrete action events.
4. The authoritative segment clock advances and processes every crossed eight-second boundary.
5. At a boundary, the open recording is finalized, a new segment begins without a visible gap, and the completed recording is handed to the echo manager.
6. Echoes advance independent playback clocks, interpolate transforms, and consume action events once per playback interval.
7. HUD and debug presentation read snapshots of the same timer and gameplay state.

Exact node callback ordering may differ, but boundary samples and strike events must belong to one well-defined segment and must never be dropped or duplicated.

## Timing model

Physics runs at 60 Hz, but sample scheduling uses an accumulator or absolute next-sample timestamp at 30 Hz. Recording must not depend on render frame rate. If a physics update crosses more than one scheduled sample time, the recorder processes all due samples rather than allowing the schedule to drift.

Likewise, segment boundaries are derived from accumulated elapsed time or an absolute boundary schedule. Crossing a boundary carries the remainder into the next segment. The timer is not reset to zero by discarding overshoot.

An eight-second segment retains 240 scheduled 30 Hz samples across `[0, 8)` plus one inclusive transform at exactly `t=8`, for a hard maximum of 241 frames. That boundary frame is also copied as the next segment’s `t=0` frame, preserving realized motion without a visible gap or cumulative timer drift. Tests encode this convention and reject unbounded growth.

## Recording data contract

A movement sample contains at least:

- time offset within the segment;
- realized world position;
- last non-zero facing direction;
- any minimal state required for smooth visual playback.

An Ink Strike event contains at least:

- time offset within the segment;
- facing direction at activation;
- any minimal value needed to reproduce the activation consistently.

Raw keyboard input is not the replay format. Recorded positions describe what actually happened after movement normalization, collision/boundary handling, strike motion, and knockback.

Finalization produces a completed recording whose sample and action collections are not exposed for mutation. Starting or resetting the next segment must not alter any recording already assigned to an echo.

## Playback contract

Each echo owns a playback clock and a reference to one completed recording. Position at time `t` is evaluated by finding the neighboring samples and interpolating between their positions; facing uses a stable sampled or event-facing value. Playback does not query the live player.

Discrete events are consumed over a half-open time interval so that an event fires once when its timestamp is crossed, not on every later frame. When the eight-second recording loops, playback resets its event cursor and each event becomes eligible exactly once in the new loop.

Echoes are translucent and carry a visible generation number. They have no solid body interaction with the live player, dummies, or one another. Their attack hitboxes can overlap compatible hurtboxes. They cannot receive damage, create recordings, or spawn echoes.

## Combat and actor states

The live player has four readable high-level states:

- `MOVE`: direct normalized eight-direction movement at approximately 270 px/s.
- `STRIKE`: a roughly 0.16-second forward lunge at approximately 620 px/s.
- `KNOCKBACK`: about 0.20 seconds of reduced or removed input control at approximately 430 px/s initial knockback speed.
- `PROTECTED`: a roughly 0.35-second post-hit window that rejects repeated hits while movement control is otherwise restored as designed.

An Ink Strike has an approximate 0.55-second cooldown. Each activation tracks targets already accepted during that activation, ensuring an overlapping hitbox cannot hit the same hurtbox every physics frame. The live player’s current strike ignores its own hurtbox. Echo strikes may hit the live player and dummies. Live-player and echo strikes never damage or destroy echoes in M1.

Training dummies use controlled, bounded motion rather than unstable rigid-body simulation. They flash on impact, receive knockback, and remain or return inside the arena without health or death.

## Scene and collision design

The main scene owns a fixed, single-screen rectangular arena with dark visible bounds, one live player, at least three dummies, and a canvas HUD. Actor motion is clamped or resolved inside the same gameplay rectangle used by debug drawing.

Collision layers and masks should make these relationships explicit:

- actor bodies do not physically collide with echoes;
- attack areas detect compatible hurtbox areas;
- a current attack excludes its source hurtbox;
- an echo attack may detect the live player and dummies;
- echo lifetime cleanup removes active areas and signal connections with the actor node.

## Echo lifecycle

At each segment boundary, the echo manager creates a new generation from the completed immutable recording. The generation loops that recording until removed. The manager retains insertion order. When adding a fourth generation, it queues the oldest echo for removal, removes its bookkeeping entry, and leaves exactly three active echoes.

Echo replacement is not a gameplay death and must not leave collision areas, timers, or dangling signal callbacks behind.

## Reset contract

`R` requests one coordinated lab reset. Reset must:

- remove all active echoes and clear echo bookkeeping;
- discard the open recording and all completed recording references owned by the lab;
- reset sample and segment schedules without accumulated remainder;
- restore the live player and all dummies to their authored starting transforms;
- clear active attacks, hit-deduplication sets, cooldown, knockback, protection, flashes, and transient presentation;
- reset generation and segment counters as defined by the UI;
- restore HUD values to the initial countdown and `0/3` echoes;
- preserve exactly one intended signal connection per relationship after repeated resets.

Reset should reuse authored nodes where practical and centralize lifecycle calls; it must not reload into duplicated managers or orphaned nodes.

## HUD and debug observability

The normal HUD reads the authoritative segment timer and displays:

- `NEXT ECHO` countdown;
- active echo count from `0/3` through `3/3`;
- controls;
- `ME, AGAIN! — ECHO LAB`.

`F1` toggles presentation only. It may draw the open segment’s path/sample points and show segment index, sample count, per-echo playback progress, hitbox state, and live-player state. Debug mode must not change simulation or establish a second timer.

## Minimum presentation

All visuals remain procedural gray-box art. The live player is solid with a heavy outline and obvious facing; echoes are translucent and numbered; dummies use a distinct silhouette. Readable, restrained feedback includes a strike scale pulse, a brief attack arc or trail, impact flashes, comfortable impact shake or an equivalent cue, and a short `INK!` pulse when a new echo spawns.

## Validation strategy

The built-in headless test runner must cover:

1. monotonic recording timestamps;
2. bounded sample count near 240 for an eight-second 30 Hz segment;
3. immutability of a completed recording after the next segment begins;
4. interpolated playback position between samples;
5. one event activation in the correct playback interval;
6. oldest-first removal when a fourth echo is added;
7. complete recording and echo-bookkeeping reset;
8. required scene/script loading without parser errors.

Engine import/parser validation and an interactive playtest remain separate gates. Manual verification should observe boundaries at 8, 16, 24, and 32 seconds, an echo strike knocking the player back, the three-echo cap, and repeated clean resets. A headless pass alone does not prove visual feel or input responsiveness.

## Future compatibility boundary

M1 stays offline. Clean separation between commands, realized simulation state, recordings, and playback should make later server-authoritative evaluation possible, but no RPCs, replication, rollback, lobbies, matchmaking, or networking abstractions are to be implemented now.
