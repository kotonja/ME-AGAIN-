class_name PlayerController
extends CharacterBody2D

## Live-only input, deterministic movement, strike and knockback simulation.

signal strike_started(facing: Vector2)
signal hit_received()

@onready var visual: PlayerVisual = $PlayerVisual
@onready var attack_hitbox: AttackHitbox = $AttackHitbox
@onready var hurtbox: Hurtbox = $Hurtbox

var facing: Vector2 = Vector2.RIGHT
var _strike_remaining: float = 0.0
var _strike_cooldown_remaining: float = 0.0
var _knockback_remaining: float = 0.0
var _protection_remaining: float = 0.0
var _knockback_velocity: Vector2 = Vector2.ZERO


func _ready() -> void:
	hurtbox.team = &"live"
	visual.set_facing(facing)


func _physics_process(delta: float) -> void:
	_strike_cooldown_remaining = maxf(0.0, _strike_cooldown_remaining - delta)
	_protection_remaining = maxf(0.0, _protection_remaining - delta)

	if _knockback_remaining > 0.0:
		_knockback_remaining = maxf(0.0, _knockback_remaining - delta)
		velocity = _knockback_velocity
		_knockback_velocity = _knockback_velocity.move_toward(Vector2.ZERO, 900.0 * delta)
	else:
		if Input.is_action_just_pressed(&"ink_strike") and _strike_cooldown_remaining <= 0.0:
			_begin_strike()
		if _strike_remaining > 0.0:
			_strike_remaining = maxf(0.0, _strike_remaining - delta)
			velocity = facing * GameplayConstants.STRIKE_LUNGE_SPEED
		else:
			var input_vector: Vector2 = Input.get_vector(
				&"move_left", &"move_right", &"move_up", &"move_down"
			)
			if input_vector.length_squared() > 0.000001:
				input_vector = input_vector.normalized()
				facing = input_vector
				visual.set_facing(facing)
			velocity = input_vector * GameplayConstants.LIVE_MOVEMENT_SPEED

	move_and_slide()
	global_position = _clamp_position(global_position, 28.0)


func receive_hit(direction: Vector2, speed: float, source: Node) -> bool:
	if source == self or _protection_remaining > 0.0:
		return false
	var safe_direction: Vector2 = direction.normalized()
	if safe_direction.length_squared() <= 0.000001:
		safe_direction = -facing
	# Knockback interrupts lunge control, while an already-started attack area
	# finishes its fixed 0.16-second activation just as its recorded echo will.
	_strike_remaining = 0.0
	_knockback_remaining = GameplayConstants.KNOCKBACK_CONTROL_LOSS_DURATION
	_protection_remaining = GameplayConstants.POST_HIT_PROTECTION_DURATION
	_knockback_velocity = safe_direction * speed
	visual.play_hit()
	hit_received.emit()
	return true


func reset_to(start_position: Vector2) -> void:
	global_position = start_position
	velocity = Vector2.ZERO
	facing = Vector2.RIGHT
	_strike_remaining = 0.0
	_strike_cooldown_remaining = 0.0
	_knockback_remaining = 0.0
	_protection_remaining = 0.0
	_knockback_velocity = Vector2.ZERO
	attack_hitbox.deactivate()
	visual.reset_visual()
	visual.set_facing(facing)


func current_state() -> StringName:
	if _knockback_remaining > 0.0:
		return &"KNOCKBACK"
	if _strike_remaining > 0.0:
		return &"STRIKE"
	if _protection_remaining > 0.0:
		return &"PROTECTED"
	return &"MOVE"


func _begin_strike() -> void:
	_strike_remaining = GameplayConstants.INK_STRIKE_DURATION
	_strike_cooldown_remaining = GameplayConstants.INK_STRIKE_COOLDOWN
	attack_hitbox.activate(facing, self, &"live")
	visual.play_strike(facing)
	strike_started.emit(facing)


func _clamp_position(value: Vector2, margin: float) -> Vector2:
	return Vector2(
		clampf(value.x, GameplayConstants.ARENA_LEFT + margin, GameplayConstants.ARENA_RIGHT - margin),
		clampf(value.y, GameplayConstants.ARENA_TOP + margin, GameplayConstants.ARENA_BOTTOM - margin)
	)
