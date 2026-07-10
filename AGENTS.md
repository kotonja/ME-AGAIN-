# ME, AGAIN! Project Rules

## Product priority

Fun core interaction > immediate readability > stability > game feel > content quantity.

## Current scope

The current milestone is M1 — Echo Lab.

Do not implement online multiplayer, Steam APIs, matchmaking, the Golden Pen mode, bots, cosmetics, progression, monetization, accounts, analytics, generated comics, voice chat, text chat, additional arenas or external services unless the game director explicitly authorizes them.

## Technology

- Godot 4.7 stable.
- Typed GDScript only.
- Desktop-first.
- Fixed physics tick rate of 60 Hz.
- Echo movement is recorded at 30 samples per second.
- No third-party dependencies without explicit approval.
- No external copyrighted assets.
- Prefer text-based project resources that are easy to inspect in Git.

## Architecture

- Use small, focused scripts and composition.
- Avoid global mutable state.
- Avoid oversized manager classes.
- Use signals when they reduce coupling.
- Keep gameplay constants centralized.
- Separate input, live-player simulation, recording, playback, combat and presentation.
- Completed echo recordings are immutable.
- Echo playback must not depend on the live player’s current input.
- Echo bodies never physically block the player.
- Attack hitboxes may interact with hurtboxes.
- Code must remain suitable for a future server-authoritative multiplayer conversion, but networking must not be implemented during M1.

## Quality

- Do not hide errors by deleting working functionality.
- Do not leave pseudocode where functioning code is required.
- Do not mark the milestone complete while parser errors or known crashes remain.
- Run headless validation and project-specific tests after meaningful code changes.
- Update documentation when constants, architecture or behavior change.
- Clearly report anything that could not be tested.
- Keep warnings low and fix warnings caused by our own code.
- Do not add features outside the active acceptance criteria.

## Handoff format

Every completed task must report:

1. Status: PASS, PARTIAL or FAIL.
2. Files created or changed.
3. Commands executed.
4. Tests and results.
5. Manual playtest observations.
6. Known issues or unverified behavior.
7. The smallest logical next task.
