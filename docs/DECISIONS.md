# Architecture Decisions

This is an append-only record of decisions that affect implementation. Changes should add a new dated entry that supersedes an earlier decision rather than silently rewriting project history.

## 2026-07-09 — Godot 4.7 stable selected

**Decision:** Build the project in Godot 4.7 stable.

**Rationale:** The project requires a fixed, explicit engine baseline for deterministic behavior, parser validation, and reproducible handoffs.

**Consequence:** Do not substitute another engine or rely on features from a different Godot release without game-director approval.

## 2026-07-09 — Typed GDScript selected

**Decision:** All game code uses typed GDScript.

**Rationale:** One native language keeps the prototype inspectable, reduces dependency surface, and lets static typing catch interface mistakes early.

**Consequence:** Do not introduce C#, GDExtension, native modules, or untyped production scripts during M1.

## 2026-07-09 — 2D top-down selected

**Decision:** M1 is a 2D top-down, single-screen desktop game.

**Rationale:** This is the clearest and least asset-dependent way to evaluate recorded paths, attack timing, and overlapping echoes.

**Consequence:** Do not add 3D systems, a scrolling camera requirement, or additional arenas during M1.

## 2026-07-09 — Online networking deferred

**Decision:** Online networking is deferred until the core mechanic passes playtesting.

**Rationale:** Networking would add complexity without answering whether eight-second self-replay is fun and readable.

**Consequence:** Keep component boundaries suitable for a future server-authoritative conversion, but implement no networking abstractions, APIs, lobbies, or matchmaking in M1.

## 2026-07-09 — Echoes record transforms and discrete actions

**Decision:** Echoes use recorded transform samples and discrete action events rather than raw keyboard input.

**Rationale:** Playback must reproduce what actually happened after movement, arena bounds, strike motion, and knockback, independent of current input or render frame rate.

**Consequence:** Sample realized state at 30 Hz, store strike timing/facing explicitly, and treat completed recordings as immutable.

## 2026-07-09 — Echo bodies do not block movement

**Decision:** Echo bodies do not physically block the live player, dummies, or other echoes.

**Rationale:** Accumulating path replays must create readable attack hazards without turning movement into collision congestion.

**Consequence:** Separate non-solid actor playback from attack-hitbox and hurtbox interactions.

## 2026-07-09 — Maximum of three active echoes

**Decision:** Each player may have at most three active echoes; adding a fourth removes the oldest.

**Rationale:** Three overlapping eight-second loops expose the mechanic while bounding visual, cognitive, and runtime load.

**Consequence:** Echo ownership remains ordered, cleanup is oldest-first, and tests must verify exactly three remain after a fourth addition.

## 2026-07-09 — No external assets in M1

**Decision:** M1 uses no third-party or external image, font, audio, shader, plugin, package, or code assets.

**Rationale:** Procedural gray-box graphics keep attention on interaction and remove licensing and pipeline risk.

**Consequence:** Use Godot primitives, built-in nodes, drawing methods, polygons, and labels only.

## 2026-07-09 — Fixed simulation and recording rates

**Decision:** Physics runs at 60 Hz and transform recording runs at 30 samples per second.

**Rationale:** An explicit rate separates simulation from rendering and gives recording/playback a testable timing contract.

**Consequence:** Sampling and segment scheduling must handle elapsed-time remainder and avoid cumulative drift.

## 2026-07-09 — Echo segments last eight seconds and loop

**Decision:** Each completed eight-second segment spawns one echo that loops its own recording until removed by the active-echo limit.

**Rationale:** Fixed repeating segments make accumulated hazards easy to study during the mechanical prototype.

**Consequence:** Every echo owns an independent playback clock and resets its event cursor at each loop without mutating source data.

## 2026-07-09 — M1 remains an offline mechanical lab

**Decision:** M1 includes only one live player, Ink Strike, training dummies, recording, echo playback, debug visibility, reset, and required procedural feedback.

**Rationale:** These systems are the minimum needed to test the core risk.

**Consequence:** Golden Pen, match rules, bots, local multiplayer, online play, progression, monetization, social features, and content expansion remain deferred.

## 2026-07-09 — Official portable Godot validates M1

**Decision:** Validate M1 with the official portable standard GDScript Godot 4.7 stable build rather than a system-wide or .NET installation.

**Rationale:** A pinned official engine makes parser, runtime, and physics evidence reproducible without changing the user’s permanent `PATH` or adding engine binaries to the repository.

**Consequence:** Validation records the release URL, exact version, ZIP and executable hashes, and keeps all downloaded engine files outside Git.

## 2026-07-09 — CI runs the complete M1 validation stack

**Decision:** GitHub Actions downloads the official Godot 4.7 standard Linux x86_64 asset, verifies its release SHA-512, imports the project, and runs model, scene/physics, and 35-second smoke suites.

**Rationale:** M1 must not return to an unverified state after later maintenance.

**Consequence:** Pull requests and pushes to `main` or `codex/**` fail when parser, deterministic mechanics, full echo lifecycle, or tracked-source cleanliness regresses. Generated `.godot/` cache stays ignored, while Godot-generated `*.gd.uid` source sidecars are versioned for stable resource identity.
