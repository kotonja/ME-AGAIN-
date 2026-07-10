class_name EchoResetAndLoadTests
extends "res://tests/test_suite_base.gd"

var _captured_boundary_recording: EchoRecording


func run() -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	var recorder: EchoRecorder = EchoRecorder.new()
	_captured_boundary_recording = null
	recorder.segment_completed.connect(_on_segment_completed)
	recorder.reset_recording(Vector2(100.0, 100.0), Vector2.RIGHT)
	recorder.advance(GameplayConstants.ECHO_SEGMENT_DURATION, Vector2(200.0, 100.0), Vector2.RIGHT)
	var had_completed_recording: bool = recorder.completed_recording_count() == 1
	var endpoint: EchoFrame = null
	if _captured_boundary_recording != null:
		endpoint = _captured_boundary_recording.get_frame(
			_captured_boundary_recording.frame_count() - 1
		)
	results.append(result(
		"segment finalization preserves the realized boundary transform",
		_captured_boundary_recording != null
			and _captured_boundary_recording.frame_count() == GameplayConstants.MAX_RECORDING_FRAMES
			and endpoint != null
			and is_equal_approx(endpoint.time_offset(), GameplayConstants.ECHO_SEGMENT_DURATION)
			and endpoint.position().is_equal_approx(Vector2(200.0, 100.0)),
		"The completed segment must include its t=8 transform before the next t=0 frame."
	))
	recorder.reset_recording(Vector2(100.0, 100.0), Vector2.RIGHT)
	results.append(result(
		"recording reset clears completed data and timing",
		had_completed_recording
			and recorder.completed_recording_count() == 0
			and recorder.segment_index() == 1
			and recorder.sample_count() == 1
			and is_equal_approx(
				recorder.time_until_next_echo(), GameplayConstants.ECHO_SEGMENT_DURATION
			),
		"Reset should leave one t=0 sample in a fresh first segment."
	))
	recorder.free()

	var required_resources: Array[String] = [
		"res://src/config/gameplay_constants.gd",
		"res://src/combat/hurtbox.gd",
		"res://src/combat/attack_hitbox.gd",
		"res://src/player/player_visual.gd",
		"res://src/player/player_controller.gd",
		"res://src/player/player.tscn",
		"res://src/training/training_dummy.gd",
		"res://src/training/training_dummy.tscn",
		"res://src/echo/echo_frame.gd",
		"res://src/echo/echo_recording.gd",
		"res://src/echo/echo_recorder.gd",
		"res://src/echo/echo_actor.gd",
		"res://src/echo/echo_actor.tscn",
		"res://src/echo/echo_manager.gd",
		"res://src/ui/debug_hud.gd",
		"res://src/main/main.gd",
		"res://src/main/main.tscn",
	]
	var all_loaded: bool = true
	var failed_paths: Array[String] = []
	for path: String in required_resources:
		var resource: Resource = ResourceLoader.load(path)
		if resource == null:
			all_loaded = false
			failed_paths.append(path)
	results.append(result(
		"required scenes and scripts load without parser errors",
		all_loaded,
		"Failed resources: %s" % ", ".join(PackedStringArray(failed_paths))
	))
	return results


func _on_segment_completed(recording: EchoRecording, _segment_index: int) -> void:
	_captured_boundary_recording = recording
