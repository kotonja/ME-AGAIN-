# M1 Human Playtest Checklist

Use this checklist with the official Godot 4.7 stable standard build. Run for at least 35 seconds before the lifecycle checks, keep the Godot Output panel visible afterward, and record observations rather than silently tuning values.

## Session record

- Tester:
- Date:
- Commit:
- Godot version:
- OS/display:
- Overall result: PASS / PARTIAL / FAIL

## Launch and readability

- [ ] The main scene opens at 1280 × 720 without an error dialog.
- [ ] The off-white arena and dark boundary are fully visible without scrolling.
- [ ] The solid live player, square dummies, and translucent numbered echoes are immediately distinguishable.
- [ ] The title, `NEXT ECHO`, active count, and controls are legible and do not cover gameplay.
- [ ] Godot Output contains no parser errors, runtime errors, or project-caused warnings.

Notes:

## Live movement and strike

- [ ] WASD movement responds immediately in all eight directions.
- [ ] Arrow-key movement also works.
- [ ] Diagonal movement does not appear faster than cardinal movement.
- [ ] The player cannot cross any arena boundary, including during a lunge or knockback.
- [ ] Facing remains visible after movement stops.
- [ ] Space and Enter each trigger Ink Strike.
- [ ] Holding or rapidly tapping strike cannot bypass the cooldown.
- [ ] Strike lunge, scale pulse, and attack arc are readable.
- [ ] A dummy flashes and moves once per accepted strike rather than every overlapping frame.

Notes:

## Echo lifecycle and combat

- [ ] Echo 1 appears at about 8 seconds with a visible `INK!` announcement.
- [ ] Echo 2 appears at about 16 seconds.
- [ ] Echo 3 appears at about 24 seconds.
- [ ] At about 32 seconds, echo 4 appears and the oldest echo disappears, leaving exactly `3/3`.
- [ ] An echo follows the recorded route closely and loops at the segment boundary.
- [ ] A recorded strike replays at approximately the original point in the route and uses its recorded facing.
- [ ] An echo strike can knock the live player back without killing or respawning it.
- [ ] Knockback, impact flash, camera feedback, temporary control loss, and protection are readable.
- [ ] Walking through an echo body is possible; only attack/hurtbox interaction creates a hit.
- [ ] Echoes cannot be damaged or destroyed by player attacks.

Notes:

## Debug and reset

- [ ] F1 shows the current recorded path/sample trail, segment, sample count, player state, hitbox state, and per-echo progress.
- [ ] Toggling F1 repeatedly does not change movement, countdown, echo cadence, or combat.
- [ ] R before the first echo restores the full eight-second countdown and authored positions.
- [ ] R after three or more echoes removes every echo and restores `0/3`.
- [ ] Pressing R repeatedly does not duplicate actors, signals, HUD elements, or impacts.
- [ ] Escape exits cleanly.

Notes:

## Director-facing observations

- Is the eight-second cadence understandable without explanation?
- Can the player predict where their next dangerous strike will return?
- Are three simultaneous echoes readable enough for M1 testing?
- Does any feedback obscure actor positions or facing?
- Record tuning requests separately; do not implement them during validation without approval.

Observations:

Completing this checklist validates M1 only. It does not authorize M2 or any excluded feature.
