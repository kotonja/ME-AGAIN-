extends SceneTree

## Deterministic 2,100-tick (35 simulated seconds at 60 Hz) full-lab smoke.

const MAIN_SCENE: PackedScene = preload("res://src/main/main.tscn")
const INPUT_DRIVER_SCRIPT: Script = preload("res://tests/support/smoke_input_driver.gd")
const PROBE_SCRIPT: Script = preload("res://tests/support/smoke_probe.gd")
const TOTAL_TICKS: int = 35 * GameplayConstants.PHYSICS_TICK_RATE

var _passed: int = 0
var _failed: int = 0
var _lab: EchoLabMain
var _driver: SmokeInputDriver
var _probe: SmokeProbe
var _boundary_ticks: Array[int] = []
var _boundary_segments: Array[int] = []
var _boundary_echo_counts: Array[int] = []
var _completed_recordings: Array[EchoRecording] = []
var _dummy_impacts: int = 0
var _player_hits: int = 0


func _init() -> void:
	call_deferred(&"_run_smoke")


func _run_smoke() -> void:
	print("ME, AGAIN! M1 DETERMINISTIC 35-SECOND SMOKE")
	_lab = MAIN_SCENE.instantiate() as EchoLabMain
	get_root().add_child(_lab)
	_lab.recorder.segment_completed.connect(_on_segment_completed)
	_lab.player.hit_received.connect(_on_player_hit)
	for child: Node in _lab.get_node("TrainingDummies").get_children():
		var dummy: TrainingDummy = child as TrainingDummy
		if dummy != null:
			dummy.impact_received.connect(_on_dummy_impact)

	_driver = INPUT_DRIVER_SCRIPT.new() as SmokeInputDriver
	_probe = PROBE_SCRIPT.new() as SmokeProbe
	_probe.target_ticks = TOTAL_TICKS
	get_root().add_child(_driver)
	get_root().add_child(_probe)
	await _probe.simulation_finished
	_driver.release_actions()

	_assert_boundary_cadence()
	_assert_recording_contract()
	_assert_final_lifecycle()
	_assert_replayed_combat()
	_assert_actor_bounds()
	await _assert_repeated_reset()

	print("SMOKE TOTAL: %d passed, %d failed, %d total" % [
		_passed, _failed, _passed + _failed
	])
	_lab.queue_free()
	_driver.queue_free()
	_probe.queue_free()
	await process_frame
	quit(0 if _failed == 0 else 1)


func _on_segment_completed(recording: EchoRecording, segment_index: int) -> void:
	_boundary_ticks.append(_driver.tick)
	_boundary_segments.append(segment_index)
	_boundary_echo_counts.append(_lab.echo_manager.active_count())
	_completed_recordings.append(recording)
	print("SMOKE BOUNDARY: tick=%d segment=%d active_echoes=%d frames=%d" % [
		_driver.tick,
		segment_index,
		_lab.echo_manager.active_count(),
		recording.frame_count(),
	])


func _on_dummy_impact() -> void:
	_dummy_impacts += 1


func _on_player_hit() -> void:
	_player_hits += 1


func _assert_boundary_cadence() -> void:
	_record(
		_boundary_ticks == [480, 960, 1440, 1920]
			and _boundary_segments == [1, 2, 3, 4]
			and _boundary_echo_counts == [1, 2, 3, 3],
		"echo boundaries occur exactly at 8/16/24/32 seconds with a three-echo cap",
		"Ticks %s; segments %s; counts %s." % [
			_boundary_ticks, _boundary_segments, _boundary_echo_counts
		]
	)


func _assert_recording_contract() -> void:
	var recordings_valid: bool = _completed_recordings.size() == 4
	for recording: EchoRecording in _completed_recordings:
		recordings_valid = (
			recordings_valid
			and recording.is_complete()
			and recording.frame_count() == GameplayConstants.MAX_RECORDING_FRAMES
		)
	_record(
		recordings_valid,
		"all four completed segments are immutable 241-frame recordings",
		"Completed recordings %d; frame counts %s." % [
			_completed_recordings.size(),
			_recording_frame_counts(),
		]
	)


func _assert_final_lifecycle() -> void:
	var generations: Array[int] = []
	var progress_valid: bool = true
	var progresses: Array[float] = []
	for node: Node in _lab.echo_manager.active_echoes():
		var echo: EchoActor = node as EchoActor
		if echo != null:
			generations.append(echo.generation_number())
			progresses.append(echo.playback_progress())
			progress_valid = progress_valid and absf(echo.playback_progress() - 0.375) <= 0.02
	var timing_valid: bool = (
		_lab.recorder.segment_index() == 5
		and is_equal_approx(_lab.recorder.time_until_next_echo(), 5.0)
		and _lab.recorder.sample_count() == 91
		and _lab.recorder.completed_recording_count() == 3
	)
	_record(
		timing_valid
			and _lab.echo_manager.active_count() == 3
			and _lab.echo_manager.get_child_count() == 3
			and generations == [2, 3, 4]
			and progress_valid,
		"tick 2100 retains generations 2/3/4 in phase and stable recorder timing",
		"Segment %d; countdown %.6f; samples %d; generations %s; progress %s." % [
			_lab.recorder.segment_index(),
			_lab.recorder.time_until_next_echo(),
			_lab.recorder.sample_count(),
			generations,
			progresses,
		]
	)


func _assert_replayed_combat() -> void:
	_record(
		_dummy_impacts >= 1 and _player_hits >= 1,
		"the scripted strike hits a dummy and its echo replay hits the live player",
		"Dummy impacts %d; live-player echo hits %d." % [_dummy_impacts, _player_hits]
	)


func _assert_actor_bounds() -> void:
	var actors_in_bounds: bool = GameplayConstants.ARENA_BOUNDS.has_point(_lab.player.global_position)
	for child: Node in _lab.get_node("TrainingDummies").get_children():
		var dummy: TrainingDummy = child as TrainingDummy
		actors_in_bounds = actors_in_bounds and dummy != null
		if dummy != null:
			actors_in_bounds = actors_in_bounds and GameplayConstants.ARENA_BOUNDS.has_point(
				dummy.global_position
			)
	for node: Node in _lab.echo_manager.active_echoes():
		var echo: EchoActor = node as EchoActor
		actors_in_bounds = actors_in_bounds and echo != null
		if echo != null:
			actors_in_bounds = actors_in_bounds and GameplayConstants.ARENA_BOUNDS.has_point(
				echo.global_position
			)
	_record(
		actors_in_bounds,
		"player, dummies, and active echoes remain inside the authored arena",
		"Player position %s." % _lab.player.global_position
	)


func _assert_repeated_reset() -> void:
	_lab.reset_lab()
	_lab.reset_lab()
	await process_frame
	_record(
		_lab.echo_manager.active_count() == 0
			and _lab.echo_manager.get_child_count() == 0
			and _lab.recorder.segment_index() == 1
			and _lab.recorder.sample_count() == 1
			and _lab.player.global_position.is_equal_approx(Vector2(640.0, 360.0)),
		"repeated reset is clean after the full 35-second lifecycle",
		"Echoes %d; segment %d; samples %d; player %s." % [
			_lab.echo_manager.active_count(),
			_lab.recorder.segment_index(),
			_lab.recorder.sample_count(),
			_lab.player.global_position,
		]
	)


func _recording_frame_counts() -> Array[int]:
	var counts: Array[int] = []
	for recording: EchoRecording in _completed_recordings:
		counts.append(recording.frame_count())
	return counts


func _record(passed: bool, name: String, detail: String) -> void:
	if passed:
		_passed += 1
		print("PASS: %s" % name)
	else:
		_failed += 1
		push_error("FAIL: %s -- %s" % [name, detail])
