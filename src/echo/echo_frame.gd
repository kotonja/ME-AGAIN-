class_name EchoFrame
extends RefCounted

## One immutable-by-API transform sample from an echo segment.

var _time_offset: float
var _position: Vector2
var _facing: Vector2


func _init(
		p_time_offset: float = 0.0,
		p_position: Vector2 = Vector2.ZERO,
		p_facing: Vector2 = Vector2.RIGHT
) -> void:
	_time_offset = p_time_offset
	_position = p_position
	_facing = _normalized_facing(p_facing)


static func create(
		p_time_offset: float,
		p_position: Vector2,
		p_facing: Vector2
) -> EchoFrame:
	return EchoFrame.new(p_time_offset, p_position, p_facing)


func time_offset() -> float:
	return _time_offset


func position() -> Vector2:
	return _position


func facing() -> Vector2:
	return _facing


func duplicate_frame() -> EchoFrame:
	return EchoFrame.new(_time_offset, _position, _facing)


static func _normalized_facing(value: Vector2) -> Vector2:
	if value.length_squared() <= 0.000001:
		return Vector2.RIGHT
	return value.normalized()
