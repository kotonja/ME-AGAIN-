class_name EchoActor
extends Node2D

## Independent looping playback. This node never reads input or records itself.

@onready var visual: PlayerVisual = $PlayerVisual
@onready var attack_hitbox: AttackHitbox = $AttackHitbox
@onready var generation_label: Label = $GenerationLabel

var _recording: EchoRecording
var _generation_number: int = 0
var _playback_clock: float = 0.0
var _event_cursor: float = -0.001
var _facing: Vector2 = Vector2.RIGHT


func configure(recording: EchoRecording, generation_number: int) -> void:
	if recording == null or not recording.is_complete():
		push_error("EchoActor requires a completed recording.")
		return
	_recording = recording
	_generation_number = generation_number
	_playback_clock = 0.0
	_event_cursor = -0.001
	global_position = _recording.evaluate_position(0.0)
	_facing = _recording.evaluate_facing(0.0)
	visual.configure_echo()
	visual.set_facing(_facing)
	generation_label.text = str(_generation_number)
	# A boundary action belongs to the instant the echo appears, not its first
	# later physics callback. The next interval starts at zero, so it cannot
	# consume this event twice.
	_fire_events(-0.001, 0.0)
	_event_cursor = 0.0


func _physics_process(delta: float) -> void:
	if _recording == null:
		return
	var duration: float = _recording.duration()
	if duration <= 0.0:
		return

	var target_time: float = _playback_clock + maxf(delta, 0.0)
	while target_time >= duration:
		_fire_events(_event_cursor, duration)
		target_time -= duration
		_event_cursor = -0.001
	_fire_events(_event_cursor, target_time)
	_event_cursor = target_time
	_playback_clock = target_time
	global_position = _recording.evaluate_position(_playback_clock)
	_facing = _recording.evaluate_facing(_playback_clock)
	visual.set_facing(_facing)


func playback_progress() -> float:
	if _recording == null or _recording.duration() <= 0.0:
		return 0.0
	return _playback_clock / _recording.duration()


func generation_number() -> int:
	return _generation_number


func shutdown() -> void:
	attack_hitbox.deactivate()
	set_physics_process(false)
	visible = false


func _fire_events(previous_time: float, current_time: float) -> void:
	for event: EchoRecording.ActionEvent in _recording.get_action_events_between(previous_time, current_time):
		if event.action() == EchoRecording.ACTION_INK_STRIKE:
			_facing = event.facing()
			visual.set_facing(_facing)
			visual.play_strike(_facing)
			attack_hitbox.activate(_facing, self, &"echo")
