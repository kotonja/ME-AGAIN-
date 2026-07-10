# M1 Engine Validation — Godot 4.7

## Status

M1 is parser-clean and passes its model, scene/physics, and deterministic full-lifecycle test suites in the official Godot 4.7 stable standard GDScript build. Interactive human observations are tracked separately in [`M1_PLAYTEST_CHECKLIST.md`](M1_PLAYTEST_CHECKLIST.md); automated results do not substitute for visual or input-feel review.

## Validated baseline

- Repository: `https://github.com/kotonja/ME-AGAIN-.git`
- Baseline commit: `93e3508ae445512138bd73a1efb623d0eb1339f5`
- Baseline message: `feat: build M1 Echo Lab prototype`
- Validation branch: `codex/m1-engine-validation`
- Baseline and `origin/main` matched before edits; the working tree was clean.

## Engine provenance

The validator is the official portable, standard GDScript Windows x86_64 release. It is stored outside the repository and was not added to `PATH`.

- Release URL: `https://github.com/godotengine/godot/releases/download/4.7-stable/Godot_v4.7-stable_win64.exe.zip`
- Version: `4.7.stable.official.5b4e0cb0f`
- Local executable: `%LOCALAPPDATA%\ME_AGAIN_Tools\Godot\4.7\Godot_v4.7-stable_win64.exe`
- ZIP SHA-256: `02A5312236F4E0209C78BCB2F52135B1963E6B8888C873C9CEE81459E60BCD71`
- Executable SHA-256: `B2CA888D5115A6CEDEE564764A2EE494A625F2EC2EDBABD010FE33C9A88A6BF8`
- ZIP size: `83,764,371` bytes.
- Executable size: `178,485,256` bytes.
- No .NET build, export templates, plugin, system-wide install, or permanent `PATH` change was used.

## Reproduction commands

Run from the repository root. On Windows, `$Godot` may point to the portable console launcher so PowerShell receives the child process exit code synchronously.

```powershell
$Godot = Join-Path $env:LOCALAPPDATA 'ME_AGAIN_Tools\Godot\4.7\Godot_v4.7-stable_win64_console.exe'

& $Godot --version
& $Godot --headless --editor --path . --quit
& $Godot --headless --path . --script res://tests/run_tests.gd
& $Godot --headless --path . --fixed-fps 60 --script res://tests/run_integration_tests.gd
& $Godot --headless --single-threaded-scene --path . --fixed-fps 60 --script res://tests/run_smoke_35s.gd
```

## Automated results

| Gate | Result | Evidence |
| --- | --- | --- |
| Exact engine version | PASS | `4.7.stable.official.5b4e0cb0f` |
| Editor import and parser | PASS | Exit `0`; global classes, scripts, and scenes imported without parser errors |
| Original model/resource suite | PASS | `11 passed, 0 failed` |
| Scene/physics integration suite | PASS | `7 passed, 0 failed` |
| Deterministic 35-second smoke | PASS | `6 passed, 0 failed`; 2,100 fixed 60 Hz ticks |
| Main-scene runtime | PASS | 600-frame and 2,100-frame headless launches exited `0` without project errors |

The integration suite instantiates real scenes and proves:

- main-scene wiring and collision layers/masks;
- normalized diagonal movement and arena clamping;
- one accepted dummy hit per live strike plus forward knockback;
- an echo attack reaching the live hurtbox and causing protected knockback;
- echo bodies not blocking live movement;
- fourth-echo oldest-first removal with generations `2, 3, 4` remaining;
- repeated reset restoring nodes, timers, positions, attacks, and signal counts.

The deterministic smoke drives a real player route and strike before node physics, then probes after the main coordinator. It proves:

- segment boundaries at ticks `480`, `960`, `1440`, and `1920`;
- active counts `1`, `2`, `3`, and `3` at 8/16/24/32 seconds;
- four complete immutable recordings with `241` frames each;
- generation `1` removed and generations `2`, `3`, `4` active at tick `2100`;
- recorder segment `5`, about `5.0` seconds to the next echo, and `91` current samples after 35 seconds;
- the scripted live strike hits a dummy and its replayed echo strike hits the player;
- player, dummies, and echoes stay in arena bounds;
- two consecutive resets remain clean after the full lifecycle.

## Continuous integration

`.github/workflows/m1-validation.yml` runs on `main`, `codex/**`, pull requests into `main`, and manual dispatch. It downloads the official standard Linux x86_64 Godot 4.7 asset, verifies the release-published SHA-512, verifies the exact engine version, then runs import, all three suites, and a tracked-source cleanliness check.

The first hosted validation completed successfully on commit `8b537897c853e533e65a3b4fe0fd294237306f2e`: [M1 Godot Validation run 29066522842](https://github.com/kotonja/ME-AGAIN-/actions/runs/29066522842). Every workflow step passed, including the official-engine hash check, exact-version check, clean import, model tests, integration tests, 35-second smoke, and tracked-source cleanliness gate.

The workflow uses no export templates, .NET build, third-party Godot package, or committed engine binary. Generated `.godot/` cache data remains ignored. Godot 4.7-generated `*.gd.uid` source sidecars are versioned so resource identities remain stable across Windows and CI imports.

## Interactive validation boundary

Automated validation proves deterministic mechanics and runtime stability, but it cannot judge perceived responsiveness, visual readability, comfort of camera shake, or whether overlapping echoes are understandable to a human. Those observations must be recorded in the human checklist without changing mechanics based only on speculation.
