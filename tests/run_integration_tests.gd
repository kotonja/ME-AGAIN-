extends SceneTree

## Scene/physics validation for M1. Run with --fixed-fps 60 so each awaited
## physics frame advances the authored 60 Hz simulation deterministically.

const MAIN_SCENE: PackedScene = preload("res://src/main/main.tscn")
const PLAYER_SCENE: PackedScene = preload("res://src/player/player.tscn")

var _passed: int = 0
var _failed: int = 0
var _dummy_impacts: int = 0
var _player_hits: int = 0


func _init() -> void:
	call_deferred(&"_run_all")


func _run_all() -> void:
	print("ME, AGAIN! M1 SCENE/PHYSICS INTEGRATION TESTS")
	await _test_main_scene_contract()
	await _test_normalized_movement_and_bounds()
	await _test_live_strike_hits_dummy_once()
	await _test_echo_strikes_live_player()
	await _test_echo_non_blocking_and_oldest_removal()
	await _test_repeated_reset_contract()
	_release_all_actions()
	print("INTEGRATION TOTAL: %d passed, %d failed, %d total" % [
		_passed, _failed, _passed + _failed
	])
	quit(0 if _failed == 0 else 1)


func _test_main_scene_contract() -> void:
	var lab: EchoLabMain = await _spawn_lab()
	var dummies: Node = lab.get_node_or_null("TrainingDummies")
	var scene_is_wired: bool = (
		lab.player != null
		and lab.recorder != null
		and lab.echo_manager != null
		and lab.hud != null
		and dummies != null
		and dummies.get_child_count() == 3
		and lab.player.hurtbox.collision_layer == 2
		and lab.player.attack_hitbox.collision_mask == 6
	)
	_record(
		scene_is_wired,
		"main scene instantiates its M1 actors and collision contract",
		"Expected one live player, three dummies, recorder, manager, HUD, and masks 2/6."
	)
	await _dispose(lab)


func _test_normalized_movement_and_bounds() -> void:
	var player: PlayerController = PLAYER_SCENE.instantiate() as PlayerController
	get_root().add_child(player)
	player.global_position = Vector2(640.0, 360.0)
	await process_frame

	var start: Vector2 = player.global_position
	Input.action_press(&"move_right")
	Input.action_press(&"move_down")
	await _wait_physics_frames(GameplayConstants.PHYSICS_TICK_RATE)
	Input.action_release(&"move_right")
	Input.action_release(&"move_down")
	var displacement: Vector2 = player.global_position - start
	var normalized_speed: bool = (
		absf(displacement.length() - GameplayConstants.LIVE_MOVEMENT_SPEED) <= 5.0
		and absf(displacement.x - displacement.y) <= 2.0
	)
	_record(
		normalized_speed,
		"diagonal live movement is normalized at the configured speed",
		"Observed displacement %s with length %.3f." % [displacement, displacement.length()]
	)

	Input.action_press(&"move_left")
	Input.action_press(&"move_up")
	await _wait_physics_frames(GameplayConstants.PHYSICS_TICK_RATE * 4)
	Input.action_release(&"move_left")
	Input.action_release(&"move_up")
	var expected_corner: Vector2 = Vector2(
		GameplayConstants.ARENA_LEFT + 28.0,
		GameplayConstants.ARENA_TOP + 28.0
	)
	_record(
		player.global_position.distance_to(expected_corner) <= 1.0,
		"live movement remains clamped inside the arena",
		"Observed %s; expected clamped corner %s." % [player.global_position, expected_corner]
	)
	await _dispose(player)


func _test_live_strike_hits_dummy_once() -> void:
	var lab: EchoLabMain = await _spawn_lab()
	var dummy: TrainingDummy = lab.get_node("TrainingDummies/DummyLeft") as TrainingDummy
	lab.player.global_position = Vector2(500.0, 300.0)
	lab.player.facing = Vector2.RIGHT
	lab.player.visual.set_facing(Vector2.RIGHT)
	dummy.global_position = Vector2(570.0, 300.0)
	_dummy_impacts = 0
	dummy.impact_received.connect(_on_dummy_impact)

	Input.action_press(&"ink_strike")
	await physics_frame
	Input.action_release(&"ink_strike")
	await _wait_physics_frames(20)
	_record(
		_dummy_impacts == 1 and dummy.global_position.x > 570.0,
		"live Ink Strike hits a dummy once and applies forward knockback",
		"Impact count %d; dummy position %s." % [_dummy_impacts, dummy.global_position]
	)
	await _dispose(lab)


func _test_echo_strikes_live_player() -> void:
	var lab: EchoLabMain = await _spawn_lab()
	var recording: EchoRecording = _make_recording(
		Vector2(575.0, 360.0),
		Vector2.RIGHT,
		true
	)
	_player_hits = 0
	lab.player.global_position = Vector2(640.0, 360.0)
	lab.player.hit_received.connect(_on_player_hit)
	var echo: EchoActor = lab.echo_manager.spawn_echo(recording)
	await _wait_physics_frames(5)
	_record(
		echo != null
			and _player_hits == 1
			and lab.player.current_state() == &"KNOCKBACK"
			and lab.player.global_position.x > 640.0,
		"an echo strike reaches the live hurtbox and applies protected knockback",
		"Hits %d; state %s; position %s." % [
			_player_hits, lab.player.current_state(), lab.player.global_position
		]
	)
	await _dispose(lab)


func _test_echo_non_blocking_and_oldest_removal() -> void:
	var lab: EchoLabMain = await _spawn_lab()
	var recording: EchoRecording = _make_recording(
		lab.player.global_position,
		Vector2.RIGHT,
		false
	)
	lab.echo_manager.spawn_echo(recording)
	var start: Vector2 = lab.player.global_position
	Input.action_press(&"move_down")
	await _wait_physics_frames(30)
	Input.action_release(&"move_down")
	var moved_through_echo: bool = lab.player.global_position.y > start.y + 100.0

	lab.echo_manager.spawn_echo(recording)
	lab.echo_manager.spawn_echo(recording)
	lab.echo_manager.spawn_echo(recording)
	await process_frame
	var generations: Array[int] = []
	for node: Node in lab.echo_manager.active_echoes():
		var echo: EchoActor = node as EchoActor
		if echo != null:
			generations.append(echo.generation_number())
	_record(
		moved_through_echo
			and lab.echo_manager.active_count() == GameplayConstants.MAX_ACTIVE_ECHOES
			and lab.echo_manager.get_child_count() == GameplayConstants.MAX_ACTIVE_ECHOES
			and generations == [2, 3, 4],
		"echo bodies do not block movement and a fourth removes generation one",
		"Moved %s; active generations %s; child count %d." % [
			lab.player.global_position - start,
			generations,
			lab.echo_manager.get_child_count(),
		]
	)
	await _dispose(lab)


func _test_repeated_reset_contract() -> void:
	var lab: EchoLabMain = await _spawn_lab()
	var recording: EchoRecording = _make_recording(
		lab.player.global_position,
		Vector2.RIGHT,
		false
	)
	for _index: int in range(3):
		lab.echo_manager.spawn_echo(recording)
	var connection_count_before: int = lab.player.strike_started.get_connections().size()
	lab.player.global_position = Vector2(900.0, 500.0)
	var dummy: TrainingDummy = lab.get_node("TrainingDummies/DummyLeft") as TrainingDummy
	dummy.global_position = Vector2(800.0, 500.0)
	lab.player.attack_hitbox.activate(Vector2.RIGHT, lab.player, &"live")
	lab.reset_lab()
	lab.reset_lab()
	await process_frame

	var reset_is_clean: bool = (
		lab.echo_manager.active_count() == 0
		and lab.echo_manager.get_child_count() == 0
		and lab.recorder.segment_index() == 1
		and lab.recorder.sample_count() == 1
		and lab.player.global_position.is_equal_approx(Vector2(640.0, 360.0))
		and dummy.global_position.is_equal_approx(Vector2(350.0, 265.0))
		and lab.player.current_state() == &"MOVE"
		and not lab.player.attack_hitbox.is_active()
		and lab.player.strike_started.get_connections().size() == connection_count_before
	)
	_record(
		reset_is_clean,
		"repeated reset restores actors, timing, attacks, echoes, and signal wiring",
		"Echoes %d; segment %d; samples %d; player %s; dummy %s; connections %d/%d." % [
			lab.echo_manager.active_count(),
			lab.recorder.segment_index(),
			lab.recorder.sample_count(),
			lab.player.global_position,
			dummy.global_position,
			lab.player.strike_started.get_connections().size(),
			connection_count_before,
		]
	)
	await _dispose(lab)


func _spawn_lab() -> EchoLabMain:
	var lab: EchoLabMain = MAIN_SCENE.instantiate() as EchoLabMain
	get_root().add_child(lab)
	await process_frame
	return lab


func _make_recording(position: Vector2, facing: Vector2, with_strike: bool) -> EchoRecording:
	var recording: EchoRecording = EchoRecording.new(1.0)
	recording.add_frame(0.0, position, facing)
	recording.add_frame(1.0, position, facing)
	if with_strike:
		recording.add_ink_strike_event(0.0, facing)
	recording.complete()
	return recording


func _wait_physics_frames(frame_count: int) -> void:
	for _index: int in range(frame_count):
		await physics_frame


func _dispose(node: Node) -> void:
	_release_all_actions()
	if is_instance_valid(node):
		node.queue_free()
	await process_frame


func _release_all_actions() -> void:
	for action: StringName in [
		&"move_up",
		&"move_down",
		&"move_left",
		&"move_right",
		&"ink_strike",
		&"reset_lab",
		&"toggle_debug",
		&"quit_game",
	]:
		Input.action_release(action)


func _on_dummy_impact() -> void:
	_dummy_impacts += 1


func _on_player_hit() -> void:
	_player_hits += 1


func _record(passed: bool, name: String, detail: String) -> void:
	if passed:
		_passed += 1
		print("PASS: %s" % name)
	else:
		_failed += 1
		push_error("FAIL: %s -- %s" % [name, detail])
