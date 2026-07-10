class_name EchoRecorder
extends Node

## Authoritative eight-second segment clock and fixed-rate transform sampler.

signal segment_completed(recording: EchoRecording, segment_index: int)

const _TIME_EPSILON: float = 0.00001

var _current_recording: EchoRecording
var _recent_completed: Array[EchoRecording] = []
var _segment_elapsed: float = 0.0
var _next_sample_time: float = 0.0
var _segment_index: int = 1
var _last_position: Vector2 = Vector2.ZERO
var _last_facing: Vector2 = Vector2.RIGHT


func reset_recording(position: Vector2, facing: Vector2) -> void:
	_recent_completed.clear()
	_segment_elapsed = 0.0
	_segment_index = 1
	_begin_segment(position, facing)


func advance(delta: float, position: Vector2, facing: Vector2) -> void:
	if _current_recording == null:
		reset_recording(position, facing)
		return
	_last_position = position
	if facing.length_squared() > 0.000001:
		_last_facing = facing.normalized()
	_segment_elapsed += maxf(delta, 0.0)
	_capture_due_samples(minf(_segment_elapsed, GameplayConstants.ECHO_SEGMENT_DURATION))

	while _segment_elapsed + _TIME_EPSILON >= GameplayConstants.ECHO_SEGMENT_DURATION:
		_finalize_segment()
		_segment_elapsed = maxf(0.0, _segment_elapsed - GameplayConstants.ECHO_SEGMENT_DURATION)
		_segment_index += 1
		_begin_segment(_last_position, _last_facing)
		_capture_due_samples(minf(_segment_elapsed, GameplayConstants.ECHO_SEGMENT_DURATION))


func record_ink_strike(facing: Vector2) -> bool:
	if _current_recording == null:
		return false
	var event_time: float = clampf(
		_segment_elapsed,
		0.0,
		GameplayConstants.ECHO_SEGMENT_DURATION
	)
	return _current_recording.add_ink_strike_event(event_time, facing)


func time_until_next_echo() -> float:
	return maxf(0.0, GameplayConstants.ECHO_SEGMENT_DURATION - _segment_elapsed)


func segment_index() -> int:
	return _segment_index


func sample_count() -> int:
	return 0 if _current_recording == null else _current_recording.frame_count()


func completed_recording_count() -> int:
	return _recent_completed.size()


func current_frames() -> Array[EchoFrame]:
	if _current_recording == null:
		var empty: Array[EchoFrame] = []
		return empty
	return _current_recording.get_frames_copy()


func current_recording_for_test() -> EchoRecording:
	return _current_recording


func _begin_segment(position: Vector2, facing: Vector2) -> void:
	_current_recording = EchoRecording.new(GameplayConstants.ECHO_SEGMENT_DURATION)
	_next_sample_time = 0.0
	_last_position = position
	_last_facing = facing.normalized() if facing.length_squared() > 0.000001 else Vector2.RIGHT
	_current_recording.add_frame(0.0, _last_position, _last_facing)
	_next_sample_time = GameplayConstants.RECORDING_INTERVAL


func _capture_due_samples(up_to_time: float) -> void:
	while (
		_next_sample_time < GameplayConstants.ECHO_SEGMENT_DURATION - _TIME_EPSILON
		and _next_sample_time <= up_to_time + _TIME_EPSILON
	):
		_current_recording.add_frame(_next_sample_time, _last_position, _last_facing)
		_next_sample_time += GameplayConstants.RECORDING_INTERVAL


func _finalize_segment() -> void:
	var completed: EchoRecording = _current_recording
	# The inclusive endpoint preserves the transform realized on the boundary
	# tick. It is also the t=0 frame of the next segment, so no visible motion
	# is dropped while the segment clock keeps its exact remainder.
	var final_frame: EchoFrame = completed.get_frame(completed.frame_count() - 1)
	if (
		final_frame == null
		or final_frame.time_offset() < GameplayConstants.ECHO_SEGMENT_DURATION - _TIME_EPSILON
	):
		completed.add_frame(
			GameplayConstants.ECHO_SEGMENT_DURATION,
			_last_position,
			_last_facing
		)
	completed.complete()
	_recent_completed.append(completed)
	while _recent_completed.size() > GameplayConstants.MAX_ACTIVE_ECHOES:
		_recent_completed.pop_front()
	segment_completed.emit(completed, _segment_index)
