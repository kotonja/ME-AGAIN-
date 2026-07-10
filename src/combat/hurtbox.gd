class_name Hurtbox
extends Area2D

## Lightweight damage receiver. Hurtboxes never create physical body blocking.

@export var team: StringName = &"neutral"

var _actor: Node


func _ready() -> void:
	_actor = get_parent()
	monitoring = false
	monitorable = true


func get_actor() -> Node:
	return _actor


func receive_hit(direction: Vector2, speed: float, source: Node) -> bool:
	if _actor == null or not _actor.has_method(&"receive_hit"):
		return false
	return bool(_actor.call(&"receive_hit", direction, speed, source))
