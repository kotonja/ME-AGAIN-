# ME, AGAIN!

`ME, AGAIN!` is a desktop, 2D top-down game prototype built with Godot 4.7 stable and typed GDScript.

> Every eight seconds, a copy of your past self appears and repeats everything you just did.

The current milestone is **M1 — Echo Lab**: one human-controlled player, training targets, and up to three looping echoes that replay recorded movement and Ink Strikes. M1 exists to prove that the core interaction is fun, readable, and technically reliable before objectives, bots, local multiplayer, online play, or commercial-game systems are introduced.

## Requirements

- Godot 4.7 stable
- Desktop environment capable of running a Godot 2D project
- No third-party plugins, packages, or assets

## Run and test

M1 has been validated with the official standard Godot `4.7.stable.official.5b4e0cb0f` build. The validated portable Windows commands are:

```powershell
$Godot = Join-Path $env:LOCALAPPDATA 'ME_AGAIN_Tools\Godot\4.7\Godot_v4.7-stable_win64_console.exe'

# Open the project in the editor.
& $Godot --editor --path .

# Import the project and validate scripts/scenes without opening a window.
& $Godot --headless --editor --path . --quit

# Launch the main scene directly.
& $Godot --path .

# Run the project test suite headlessly.
& $Godot --headless --path . --script res://tests/run_tests.gd

# Run real scene/physics integration tests.
& $Godot --headless --path . --fixed-fps 60 --script res://tests/run_integration_tests.gd

# Run the deterministic 2,100-tick / 35-second M1 smoke.
& $Godot --headless --single-threaded-scene --path . --fixed-fps 60 --script res://tests/run_smoke_35s.gd
```

The portable engine is stored outside the repository and was not added to the system `PATH`. On another machine, point `$Godot` or `godot` to the official standard Godot 4.7 executable. See [`docs/M1_VALIDATION.md`](docs/M1_VALIDATION.md) for hashes, exact results, and CI behavior, and [`docs/M1_PLAYTEST_CHECKLIST.md`](docs/M1_PLAYTEST_CHECKLIST.md) for the human review gate.

## Controls

| Action | Input |
| --- | --- |
| Move | `WASD` or arrow keys |
| Ink Strike | `Space` or `Enter` |
| Reset Echo Lab | `R` |
| Toggle debug view | `F1` |
| Quit | `Escape` |

## M1 behavior

- The live player moves in eight directions and remains inside a single-screen arena.
- An Ink Strike lunges forward, briefly activates a hitbox, and obeys a cooldown.
- The game records the live player’s realized transforms at 30 samples per second plus discrete strike events.
- Every eight seconds, the completed segment becomes a looping echo recording and a fresh segment begins immediately.
- Echoes replay independently of current input, can strike the player and dummies, and never body-block the player.
- At most three echoes remain active; creating a fourth removes the oldest.
- `R` restores the complete laboratory to its initial state.
- `F1` exposes recording, playback, hitbox, timer, and player-state diagnostics.

## Repository layout

```text
res://
  project.godot
  AGENTS.md
  README.md
  docs/
  src/
    main/
    config/
    player/
    echo/
    combat/
    training/
    ui/
  tests/
```

Architecture, constraints, and validation expectations are documented in [`docs/TECHNICAL_DESIGN.md`](docs/TECHNICAL_DESIGN.md). The exact M1 work sequence is in [`docs/M1_IMPLEMENTATION_PLAN.md`](docs/M1_IMPLEMENTATION_PLAN.md).

## Scope and ownership

This repository is a proprietary commercial project. No open-source license is included. M1 must not expand into later milestones without explicit game-director authorization.
