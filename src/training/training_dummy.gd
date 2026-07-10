class_name TrainingDummy
extends CharacterBody2D

## Stable kinematic target: knockback, brief flash, no health or rigid-body state.

signal impact_received()

@onready var hurtbox: Hurtbox = $Hurtbox

var _start_position: Vector2
var _knockback_velocity: Vector2 = Vector2.ZERO
var _knockback_remaining: float = 0.0
var _flash_remaining: float = 0.0
var _protection_remaining: float = 0.0


func _ready() -> void:
	_start_position = global_position
	hurtbox.team = &"dummy"
	queue_redraw()


func _physics_process(delta: float) -> void:
	_flash_remaining = maxf(0.0, _flash_remaining - delta)
	_protection_remaining = maxf(0.0, _protection_remaining - delta)
	if _knockback_remaining > 0.0:
		_knockback_remaining = maxf(0.0, _knockback_remaining - delta)
		velocity = _knockback_velocity
		_knockback_velocity = _knockback_velocity.move_toward(Vector2.ZERO, 1100.0 * delta)
		move_and_slide()
		global_position = _clamp_position(global_position, 26.0)
	else:
		velocity = Vector2.ZERO
	queue_redraw()


func receive_hit(direction: Vector2, speed: float, _source: Node) -> bool:
	if _protection_remaining > 0.0:
		return false
	var safe_direction: Vector2 = direction.normalized()
	if safe_direction.length_squared() <= 0.000001:
		safe_direction = Vector2.RIGHT
	_knockback_velocity = safe_direction * speed * 0.78
	_knockback_remaining = 0.22
	_protection_remaining = 0.08
	_flash_remaining = 0.16
	impact_received.emit()
	queue_redraw()
	return true


func reset_dummy() -> void:
	global_position = _start_position
	velocity = Vector2.ZERO
	_knockback_velocity = Vector2.ZERO
	_knockback_remaining = 0.0
	_flash_remaining = 0.0
	_protection_remaining = 0.0
	queue_redraw()


func _clamp_position(value: Vector2, margin: float) -> Vector2:
	return Vector2(
		clampf(value.x, GameplayConstants.ARENA_LEFT + margin, GameplayConstants.ARENA_RIGHT - margin),
		clampf(value.y, GameplayConstants.ARENA_TOP + margin, GameplayConstants.ARENA_BOTTOM - margin)
	)


func _draw() -> void:
	var outline: Color = Color(0.12, 0.1, 0.08, 1.0)
	var fill: Color = Color(0.86, 0.58, 0.25, 1.0)
	if _flash_remaining > 0.0:
		fill = Color(1.0, 0.97, 0.78, 1.0)
	draw_rect(Rect2(-25.0, -25.0, 50.0, 50.0), outline, true)
	draw_rect(Rect2(-19.0, -19.0, 38.0, 38.0), fill, true)
	draw_circle(Vector2.ZERO, 12.0, outline)
	draw_circle(Vector2.ZERO, 6.0, Color(0.96, 0.9, 0.7, 1.0))
	draw_line(Vector2(-15.0, 0.0), Vector2(15.0, 0.0), outline, 2.0)
	draw_line(Vector2(0.0, -15.0), Vector2(0.0, 15.0), outline, 2.0)
