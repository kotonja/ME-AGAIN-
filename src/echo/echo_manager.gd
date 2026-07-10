class_name EchoManager
extends Node

## Owns echo generations and enforces oldest-first removal at three actors.

signal echo_count_changed(active_count: int)

const ECHO_SCENE: PackedScene = preload("res://src/echo/echo_actor.tscn")

var _active_echoes: Array[Node] = []
var _generation_counter: int = 0


func spawn_echo(recording: EchoRecording) -> EchoActor:
	if recording == null or not recording.is_complete():
		push_error("EchoManager refused an incomplete recording.")
		return null
	var echo: EchoActor = ECHO_SCENE.instantiate() as EchoActor
	if echo == null:
		push_error("Echo scene did not instantiate as EchoActor.")
		return null
	add_child(echo)
	_generation_counter += 1
	echo.configure(recording, _generation_counter)
	track_echo(echo)
	return echo


func track_echo(echo: Node) -> void:
	if echo == null:
		return
	_active_echoes.append(echo)
	while _active_echoes.size() > GameplayConstants.MAX_ACTIVE_ECHOES:
		var oldest: Node = _active_echoes.pop_front() as Node
		_free_echo(oldest)
	echo_count_changed.emit(_active_echoes.size())


func reset_echoes() -> void:
	for echo: Node in _active_echoes:
		_free_echo(echo)
	_active_echoes.clear()
	_generation_counter = 0
	echo_count_changed.emit(0)


func active_count() -> int:
	return _active_echoes.size()


func active_echoes() -> Array[Node]:
	var result: Array[Node] = []
	for echo: Node in _active_echoes:
		if is_instance_valid(echo):
			result.append(echo)
	return result


func _free_echo(echo: Node) -> void:
	if not is_instance_valid(echo):
		return
	if echo.has_method(&"shutdown"):
		echo.call(&"shutdown")
	if echo.is_inside_tree():
		echo.queue_free()
	else:
		echo.free()
