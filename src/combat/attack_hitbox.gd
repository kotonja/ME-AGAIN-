class_name AttackHitbox
extends Area2D

## A short-lived attack area with per-activation target deduplication.

signal target_hit(target: Node)

@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var _source_actor: Node
var _source_team: StringName = &"neutral"
var _knockback_speed: float = GameplayConstants.KNOCKBACK_SPEED
var _strike_direction: Vector2 = Vector2.RIGHT
var _active_remaining: float = 0.0
var _hit_target_ids: Dictionary = {}


func _ready() -> void:
	monitoring = false
	monitorable = false
	collision_shape.disabled = true
	area_entered.connect(_on_area_entered)
	set_physics_process(false)


func activate(
		direction: Vector2,
		source_actor: Node,
		source_team: StringName,
		knockback_speed: float = GameplayConstants.KNOCKBACK_SPEED
) -> void:
	var safe_direction: Vector2 = direction.normalized()
	if safe_direction.length_squared() <= 0.000001:
		safe_direction = Vector2.RIGHT
	_source_actor = source_actor
	_source_team = source_team
	_knockback_speed = knockback_speed
	_strike_direction = safe_direction
	_hit_target_ids.clear()
	_active_remaining = GameplayConstants.INK_STRIKE_DURATION
	position = safe_direction * 42.0
	rotation = safe_direction.angle()
	monitoring = true
	collision_shape.set_deferred(&"disabled", false)
	set_physics_process(true)
	call_deferred(&"_apply_current_overlaps")


func deactivate() -> void:
	_active_remaining = 0.0
	monitoring = false
	collision_shape.set_deferred(&"disabled", true)
	_hit_target_ids.clear()
	set_physics_process(false)


func is_active() -> bool:
	return _active_remaining > 0.0


func _physics_process(delta: float) -> void:
	_active_remaining = maxf(0.0, _active_remaining - delta)
	if _active_remaining <= 0.0:
		deactivate()


func _apply_current_overlaps() -> void:
	if not monitoring:
		return
	for area: Area2D in get_overlapping_areas():
		_on_area_entered(area)


func _on_area_entered(area: Area2D) -> void:
	if not monitoring:
		return
	var hurtbox: Hurtbox = area as Hurtbox
	if hurtbox == null or hurtbox.team == _source_team:
		return
	var target_id: int = hurtbox.get_instance_id()
	if _hit_target_ids.has(target_id):
		return
	_hit_target_ids[target_id] = true

	if hurtbox.receive_hit(_strike_direction, _knockback_speed, _source_actor):
		target_hit.emit(hurtbox.get_actor())
