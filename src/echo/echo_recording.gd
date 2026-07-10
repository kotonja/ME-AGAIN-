class_name EchoRecording
extends RefCounted

## Mutable while recording and immutable-by-API after complete() succeeds.
## Playback reads recorded transform results, never live input.

const ACTION_INK_STRIKE: StringName = &"ink_strike"
const _TIME_EPSILON: float = 0.00001


class ActionEvent extends RefCounted:
	var _time_offset: float
	var _action: StringName
	var _facing: Vector2

	func _init(
			p_time_offset: float = 0.0,
			p_action: StringName = &"",
			p_facing: Vector2 = Vector2.RIGHT
	) -> void:
		_time_offset = p_time_offset
		_action = p_action
		_facing = p_facing.normalized() if p_facing.length_squared() > 0.000001 else Vector2.RIGHT

	func time_offset() -> float:
		return _time_offset

	func action() -> StringName:
		return _action

	func facing() -> Vector2:
		return _facing

	func duplicate_event() -> ActionEvent:
		return ActionEvent.new(_time_offset, _action, _facing)


var _segment_duration: float
var _frames: Array[EchoFrame] = []
var _action_events: Array[ActionEvent] = []
var _is_complete: bool = false


func _init(p_duration: float = GameplayConstants.ECHO_SEGMENT_DURATION) -> void:
	_segment_duration = maxf(p_duration, 0.0)


func add_frame(time_offset: float, position: Vector2, facing: Vector2) -> bool:
	return append_frame(EchoFrame.new(time_offset, position, facing))


func append_frame(frame: EchoFrame) -> bool:
	if _is_complete or frame == null:
		return false
	if _frames.size() >= GameplayConstants.MAX_RECORDING_FRAMES:
		return false
	var sample_time: float = frame.time_offset()
	if not _is_valid_time(sample_time):
		return false
	if not _frames.is_empty():
		var previous: EchoFrame = _frames[_frames.size() - 1]
		if sample_time <= previous.time_offset():
			return false
	_frames.append(frame.duplicate_frame())
	return true


func add_ink_strike_event(time_offset: float, facing: Vector2) -> bool:
	return add_action_event(time_offset, ACTION_INK_STRIKE, facing)


func add_action_event(time_offset: float, action: StringName, facing: Vector2) -> bool:
	return append_action_event(ActionEvent.new(time_offset, action, facing))


func append_action_event(event: ActionEvent) -> bool:
	if _is_complete or event == null or event.action().is_empty():
		return false
	if not _is_valid_time(event.time_offset()):
		return false
	if not _action_events.is_empty():
		var previous: ActionEvent = _action_events[_action_events.size() - 1]
		if event.time_offset() < previous.time_offset():
			return false
	_action_events.append(event.duplicate_event())
	return true


func complete() -> bool:
	if _is_complete:
		return false
	_is_complete = true
	return true


func is_complete() -> bool:
	return _is_complete


func frame_count() -> int:
	return _frames.size()


func action_count() -> int:
	return _action_events.size()


func duration() -> float:
	return _segment_duration


func get_frame(index: int) -> EchoFrame:
	if index < 0 or index >= _frames.size():
		return null
	return _frames[index].duplicate_frame()


func get_frames_copy() -> Array[EchoFrame]:
	var result: Array[EchoFrame] = []
	result.resize(_frames.size())
	for index: int in range(_frames.size()):
		result[index] = _frames[index].duplicate_frame()
	return result


func get_action_event(index: int) -> ActionEvent:
	if index < 0 or index >= _action_events.size():
		return null
	return _action_events[index].duplicate_event()


func get_action_events_copy() -> Array[ActionEvent]:
	var result: Array[ActionEvent] = []
	result.resize(_action_events.size())
	for index: int in range(_action_events.size()):
		result[index] = _action_events[index].duplicate_event()
	return result


## Returns events in (previous_time, current_time]. A caller starting at zero
## should pass a small negative previous_time so an event at t=0 is included.
func get_action_events_between(previous_time: float, current_time: float) -> Array[ActionEvent]:
	var result: Array[ActionEvent] = []
	if current_time < previous_time:
		return result
	for event: ActionEvent in _action_events:
		var event_time: float = event.time_offset()
		if event_time > previous_time and event_time <= current_time:
			result.append(event.duplicate_event())
	return result


func evaluate_position(playback_time: float) -> Vector2:
	if _frames.is_empty():
		return Vector2.ZERO
	if _frames.size() == 1:
		return _frames[0].position()
	var pair: Vector2i = _find_frame_pair(playback_time)
	if pair.x == pair.y:
		return _frames[pair.x].position()
	var before: EchoFrame = _frames[pair.x]
	var after: EchoFrame = _frames[pair.y]
	var span: float = after.time_offset() - before.time_offset()
	if span <= _TIME_EPSILON:
		return after.position()
	var weight: float = clampf((playback_time - before.time_offset()) / span, 0.0, 1.0)
	return before.position().lerp(after.position(), weight)


func evaluate_facing(playback_time: float) -> Vector2:
	if _frames.is_empty():
		return Vector2.RIGHT
	if _frames.size() == 1:
		return _frames[0].facing()
	var pair: Vector2i = _find_frame_pair(playback_time)
	if pair.x == pair.y:
		return _frames[pair.x].facing()
	var before: EchoFrame = _frames[pair.x]
	var after: EchoFrame = _frames[pair.y]
	var span: float = after.time_offset() - before.time_offset()
	if span <= _TIME_EPSILON:
		return after.facing()
	var weight: float = clampf((playback_time - before.time_offset()) / span, 0.0, 1.0)
	var blended: Vector2 = before.facing().lerp(after.facing(), weight)
	if blended.length_squared() <= 0.000001:
		return after.facing()
	return blended.normalized()


func _find_frame_pair(playback_time: float) -> Vector2i:
	if playback_time <= _frames[0].time_offset():
		return Vector2i(0, 0)
	var final_index: int = _frames.size() - 1
	if playback_time >= _frames[final_index].time_offset():
		return Vector2i(final_index, final_index)

	var low: int = 0
	var high: int = final_index
	while low + 1 < high:
		var middle: int = low + ((high - low) >> 1)
		if _frames[middle].time_offset() <= playback_time:
			low = middle
		else:
			high = middle
	return Vector2i(low, high)


func _is_valid_time(value: float) -> bool:
	return value >= 0.0 and value <= _segment_duration and not is_nan(value) and not is_inf(value)
