class_name PlayerVisual
extends Node2D

## Procedural presentation shared by the live player and translucent echoes.

var _facing: Vector2 = Vector2.RIGHT
var _strike_facing: Vector2 = Vector2.RIGHT
var _is_echo: bool = false
var _strike_remaining: float = 0.0
var _hit_remaining: float = 0.0


func _process(delta: float) -> void:
	_strike_remaining = maxf(0.0, _strike_remaining - delta)
	_hit_remaining = maxf(0.0, _hit_remaining - delta)
	var pulse: float = 0.0
	if _strike_remaining > 0.0:
		pulse = sin((_strike_remaining / GameplayConstants.INK_STRIKE_DURATION) * PI)
	scale = Vector2(1.0 + pulse * 0.22, 1.0 - pulse * 0.12)
	queue_redraw()


func set_facing(value: Vector2) -> void:
	if value.length_squared() > 0.000001:
		_facing = value.normalized()
	queue_redraw()


func configure_echo() -> void:
	_is_echo = true
	queue_redraw()


func play_strike(strike_facing: Vector2 = Vector2.ZERO) -> void:
	_strike_facing = (
		strike_facing.normalized()
		if strike_facing.length_squared() > 0.000001
		else _facing
	)
	_strike_remaining = GameplayConstants.INK_STRIKE_DURATION
	queue_redraw()


func play_hit() -> void:
	_hit_remaining = 0.16
	queue_redraw()


func reset_visual() -> void:
	_strike_remaining = 0.0
	_hit_remaining = 0.0
	_strike_facing = _facing
	scale = Vector2.ONE
	queue_redraw()


func _draw() -> void:
	var outline: Color = Color(0.08, 0.075, 0.07, 0.65 if _is_echo else 1.0)
	var fill: Color = Color(0.22, 0.58, 0.78, 0.42) if _is_echo else Color(0.12, 0.48, 0.72, 1.0)
	if _hit_remaining > 0.0:
		fill = Color(1.0, 0.97, 0.82, 0.75 if _is_echo else 1.0)
	draw_circle(Vector2.ZERO, 25.0, outline)
	draw_circle(Vector2.ZERO, 19.0, fill)

	var perpendicular: Vector2 = Vector2(-_facing.y, _facing.x)
	draw_line(_facing * 8.0, _facing * 31.0, outline, 5.0, true)
	var arrow: PackedVector2Array = PackedVector2Array([
		_facing * 35.0,
		_facing * 23.0 + perpendicular * 7.0,
		_facing * 23.0 - perpendicular * 7.0,
	])
	draw_colored_polygon(arrow, outline)

	if _strike_remaining > 0.0:
		var arc_color: Color = Color(0.08, 0.07, 0.06, 0.5 if _is_echo else 0.9)
		var angle: float = _strike_facing.angle()
		draw_arc(Vector2.ZERO, 47.0, angle - 0.72, angle + 0.72, 20, arc_color, 7.0, true)
