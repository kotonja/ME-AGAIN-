class_name EchoLabMain
extends Node2D

## M1 lab coordinator: wiring, lifecycle, authoritative HUD snapshot and debug draw.

const BACKGROUND_COLOR: Color = Color(0.965, 0.95, 0.905, 1.0)
const ARENA_COLOR: Color = Color(0.91, 0.895, 0.85, 1.0)
const INK_COLOR: Color = Color(0.1, 0.09, 0.08, 1.0)

@onready var camera: Camera2D = $Camera2D
@onready var player: PlayerController = $Player
@onready var recorder: EchoRecorder = $EchoRecorder
@onready var echo_manager: EchoManager = $EchoManager
@onready var hud: DebugHUD = $HUD

var _dummies: Array[TrainingDummy] = []
var _player_start: Vector2
var _debug_visible: bool = false
var _shake_remaining: float = 0.0
var _shake_phase: float = 0.0


func _ready() -> void:
	_player_start = player.global_position
	for child: Node in $TrainingDummies.get_children():
		var dummy: TrainingDummy = child as TrainingDummy
		if dummy != null:
			_dummies.append(dummy)
			dummy.impact_received.connect(_on_impact)
	player.strike_started.connect(_on_player_strike_started)
	player.hit_received.connect(_on_impact)
	recorder.segment_completed.connect(_on_segment_completed)
	recorder.reset_recording(player.global_position, player.facing)
	hud.set_debug_visible(false)
	queue_redraw()


func _physics_process(delta: float) -> void:
	# Main runs after the live player (priorities are authored in main.tscn), so
	# each 30 Hz sample sees the transform realized by this physics tick.
	recorder.advance(delta, player.global_position, player.facing)
	_update_camera_shake(delta)
	_update_hud()
	if _debug_visible:
		queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"reset_lab"):
		reset_lab()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"toggle_debug"):
		_debug_visible = not _debug_visible
		hud.set_debug_visible(_debug_visible)
		queue_redraw()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"quit_game"):
		get_tree().quit()


func reset_lab() -> void:
	echo_manager.reset_echoes()
	player.reset_to(_player_start)
	for dummy: TrainingDummy in _dummies:
		dummy.reset_dummy()
	recorder.reset_recording(player.global_position, player.facing)
	_shake_remaining = 0.0
	camera.offset = Vector2.ZERO
	hud.reset_display()
	_update_hud()
	queue_redraw()


func _on_player_strike_started(strike_facing: Vector2) -> void:
	recorder.record_ink_strike(strike_facing)


func _on_segment_completed(recording: EchoRecording, _segment_index: int) -> void:
	var echo: EchoActor = echo_manager.spawn_echo(recording)
	if echo != null:
		hud.show_echo_announcement(echo.generation_number())


func _on_impact() -> void:
	_shake_remaining = 0.12
	_shake_phase = 0.0


func _update_camera_shake(delta: float) -> void:
	if _shake_remaining <= 0.0:
		camera.offset = Vector2.ZERO
		return
	_shake_remaining = maxf(0.0, _shake_remaining - delta)
	_shake_phase += delta * 52.0
	var amplitude: float = 5.0 * (_shake_remaining / 0.12)
	camera.offset = Vector2(
		sin(_shake_phase * 1.7),
		cos(_shake_phase * 2.3)
	) * amplitude


func _update_hud() -> void:
	var playback_lines: Array[String] = []
	for node: Node in echo_manager.active_echoes():
		var echo: EchoActor = node as EchoActor
		if echo != null:
			playback_lines.append(
				"Echo %d playback: %5.1f%%" % [
					echo.generation_number(), echo.playback_progress() * 100.0
				]
			)
	hud.update_snapshot(
		recorder.time_until_next_echo(),
		echo_manager.active_count(),
		recorder.segment_index(),
		recorder.sample_count(),
		player.current_state(),
		player.attack_hitbox.is_active(),
		playback_lines
	)


func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), BACKGROUND_COLOR, true)
	var arena: Rect2 = GameplayConstants.arena_bounds()
	draw_rect(arena, ARENA_COLOR, true)

	var grid_color: Color = Color(0.15, 0.14, 0.12, 0.075)
	var x: float = arena.position.x + 80.0
	while x < arena.end.x:
		draw_line(Vector2(x, arena.position.y), Vector2(x, arena.end.y), grid_color, 1.0)
		x += 80.0
	var y: float = arena.position.y + 80.0
	while y < arena.end.y:
		draw_line(Vector2(arena.position.x, y), Vector2(arena.end.x, y), grid_color, 1.0)
		y += 80.0
	draw_rect(arena, INK_COLOR, false, 7.0)

	if not _debug_visible:
		return
	var frames: Array[EchoFrame] = recorder.current_frames()
	if frames.size() >= 2:
		var path: PackedVector2Array = PackedVector2Array()
		for frame: EchoFrame in frames:
			path.append(frame.position())
		draw_polyline(path, Color(0.0, 0.72, 0.92, 0.82), 3.0, true)
	for index: int in range(0, frames.size(), 6):
		draw_circle(frames[index].position(), 3.0, Color(0.0, 0.48, 0.68, 0.9))
