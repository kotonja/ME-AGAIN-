class_name GameplayConstants
extends RefCounted

## Central tuning values for M1 - Echo Lab.

const PHYSICS_TICK_RATE: int = 60
const RECORDING_RATE: int = 30
const RECORDING_INTERVAL: float = 1.0 / float(RECORDING_RATE)
const ECHO_SEGMENT_DURATION: float = 8.0
const EXPECTED_SAMPLES_PER_SEGMENT: int = int(ECHO_SEGMENT_DURATION * RECORDING_RATE)
## Allows an optional endpoint sample at exactly 8.0 seconds while preventing
## an individual segment from growing without bound.
const MAX_RECORDING_FRAMES: int = EXPECTED_SAMPLES_PER_SEGMENT + 1
const MAX_ACTIVE_ECHOES: int = 3

const LIVE_MOVEMENT_SPEED: float = 270.0
const INK_STRIKE_DURATION: float = 0.16
const INK_STRIKE_COOLDOWN: float = 0.55
const STRIKE_LUNGE_SPEED: float = 620.0
const KNOCKBACK_SPEED: float = 430.0
const KNOCKBACK_CONTROL_LOSS_DURATION: float = 0.20
const POST_HIT_PROTECTION_DURATION: float = 0.35

const ARENA_LEFT: float = 80.0
const ARENA_TOP: float = 110.0
const ARENA_RIGHT: float = 1200.0
const ARENA_BOTTOM: float = 640.0
const ARENA_BOUNDS: Rect2 = Rect2(
	ARENA_LEFT,
	ARENA_TOP,
	ARENA_RIGHT - ARENA_LEFT,
	ARENA_BOTTOM - ARENA_TOP
)


static func arena_bounds() -> Rect2:
	return ARENA_BOUNDS
